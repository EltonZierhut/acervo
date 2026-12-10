require "test_helper"

class StudyApiTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:owner) }

  # 2026-12-10 é quinta-feira (dia 4).
  NOW = Time.zone.local(2026, 12, 10, 9, 0)

  def create_topic(**attrs)
    post api_v1_study_topics_path, as: :json, params: { topic: { name: "Arquitetura", weekdays: [ 4 ], **attrs } }
    assert_response :created
    json
  end

  def create_item(topic_id, **attrs)
    post api_v1_study_topic_items_path(topic_id), as: :json, params: { item: { kind: "book", title: "Cap. 1", **attrs } }
    assert_response :created
    json
  end

  test "sem temas: hoje sem sugestão e a trilha inicial cria os cinco temas uma vez só" do
    travel_to NOW do
      get api_v1_study_today_path
      assert_response :ok
      assert_equal [ "2026-12-10", nil, nil, 0 ], json.values_at("study_date", "session", "suggestion", "topics_count")
      assert_equal({ "daily_minutes" => 30, "weekly_goal" => 5, "count_weekends" => false, "free_days_per_month" => 2 }, json["settings"])

      post defaults_api_v1_study_topics_path, as: :json
      assert_response :created
      assert_equal 5, json["data"].size
      assert_equal 1, json["data"].first["pending_items"]

      post defaults_api_v1_study_topics_path, as: :json
      assert_response :unprocessable_entity

      get api_v1_study_today_path
      assert_equal "Liderança sem autoridade", json.dig("suggestion", "topic", "name")
      assert_equal "book", json.dig("suggestion", "item", "kind")
    end
  end

  test "sessão do dia: começa, pausa, retoma, encerra e atualiza o progresso" do
    topic = create_topic
    item = create_item(topic["id"])

    travel_to NOW do
      get api_v1_study_today_path
      assert_equal [ topic["id"], item["id"] ], [ json.dig("suggestion", "topic", "id"), json.dig("suggestion", "item", "id") ]

      post api_v1_study_sessions_path, as: :json, params: { session: { topic_id: topic["id"] } }
      assert_response :created
      assert_equal [ "in_progress", item["id"], "Cap. 1" ], json.values_at("status", "item_id", "item_title")
      assert json["running_since"]
      assert_equal "Cap. 1", json.dig("item", "title")

      post api_v1_study_sessions_path, as: :json, params: { session: { topic_id: topic["id"] } }
      assert_response :unprocessable_entity
    end

    session_id = Study::Session.last.id
    travel_to NOW + 10.minutes do
      post pause_api_v1_study_session_path(session_id), as: :json
      assert_response :ok
      assert_equal [ 600, nil ], json.values_at("elapsed_seconds", "running_since")
    end
    travel_to NOW + 20.minutes do
      post resume_api_v1_study_session_path(session_id), as: :json
      assert json["running_since"]
    end
    travel_to NOW + 45.minutes do
      post finish_api_v1_study_session_path(session_id), as: :json, params: { session: { learning: "" } }
      assert_response :unprocessable_entity
      assert json["fields"].key?("learning")

      post finish_api_v1_study_session_path(session_id), as: :json,
           params: { session: { learning: "Particionamento por hash", rating: 5, item_done: true } }
      assert_response :ok
      assert_equal [ "done", 35 * 60, 5, true ], json["session"].values_at("status", "elapsed_seconds", "rating", "counts")
      assert_equal [ 1, 1 ], json["progress"].values_at("streak", "week_done")

      get api_v1_study_today_path
      assert_equal "done", json.dig("session", "status")
      assert_nil json["suggestion"]

      get api_v1_study_topic_items_path(topic["id"])
      assert json["data"].first["done_at"]
    end
  end

  test "começar com outro material: precisa ser pendente do tema" do
    topic = create_topic
    other = create_topic(name: "Escrita")
    foreign = create_item(other["id"])
    chosen = create_item(topic["id"], title: "Cap. 2")

    travel_to NOW do
      post api_v1_study_sessions_path, as: :json, params: { session: { topic_id: topic["id"], item_id: foreign["id"] } }
      assert_response :unprocessable_entity

      post api_v1_study_sessions_path, as: :json, params: { session: { topic_id: topic["id"], item_id: chosen["id"] } }
      assert_response :created
      assert_equal chosen["id"], json["item_id"]
    end
  end

  test "hoje mostra os próximos materiais do tema e a sessão em andamento troca de material" do
    topic = create_topic
    first = create_item(topic["id"], title: "Cap. 1")
    second = create_item(topic["id"], title: "Cap. 2")
    third = create_item(topic["id"], title: "Cap. 3")
    other = create_item(create_topic(name: "Escrita")["id"], title: "ADR")

    travel_to NOW do
      get api_v1_study_today_path
      assert_equal first["id"], json.dig("suggestion", "item", "id")
      assert_equal [ second["id"], third["id"] ], json["upcoming"].map { |i| i["id"] }

      post api_v1_study_sessions_path, as: :json, params: { session: { topic_id: topic["id"] } }
      session_id = json["id"]

      post change_item_api_v1_study_session_path(session_id), as: :json, params: { item_id: third["id"] }
      assert_response :ok
      assert_equal [ third["id"], "Cap. 3", "Cap. 3" ], [ json["item_id"], json["item_title"], json.dig("item", "title") ]

      post change_item_api_v1_study_session_path(session_id), as: :json, params: { item_id: other["id"] }
      assert_response :unprocessable_entity
      assert json["fields"].key?("item_id")

      get api_v1_study_today_path
      assert_equal [ first["id"], second["id"] ], json["upcoming"].map { |i| i["id"] }

      # Material apagado no meio da sessão: o título fica, o material some e dá para trocar.
      delete api_v1_study_item_path(third["id"]), as: :json
      get api_v1_study_today_path
      assert_nil json.dig("session", "item")
      assert_equal "Cap. 3", json.dig("session", "item_title")
      post change_item_api_v1_study_session_path(session_id), as: :json, params: { item_id: first["id"] }
      assert_response :ok
      assert_equal "Cap. 1", json["item_title"]
    end
  end

  test "pular e usar folga" do
    topic = create_topic
    travel_to NOW do
      post api_v1_study_today_skip_path, as: :json, params: { free_day: true }
      assert_response :created
      assert_equal [ "skipped", true ], json["session"].values_at("status", "free_day")
      assert_equal 1, json.dig("progress", "free_days_left")
      assert_equal topic["id"], json.dig("suggestion", "topic", "id"), "ainda dá para estudar depois de pular"

      post api_v1_study_sessions_path, as: :json, params: { session: { topic_id: topic["id"] } }
      assert_response :created

      post api_v1_study_today_skip_path, as: :json, params: { free_day: false }
      assert_response :unprocessable_entity
    end
  end

  test "histórico: lista paginada, busca, edição e exclusão" do
    topic = create_topic
    [ [ NOW - 2.days, "Replicação síncrona" ], [ NOW - 1.day, "Filas e backpressure" ] ].each do |time, learning|
      id = travel_to(time) do
        post api_v1_study_sessions_path, as: :json, params: { session: { topic_id: topic["id"] } }
        json["id"]
      end
      travel_to(time + 30.minutes) do
        post finish_api_v1_study_session_path(id), as: :json, params: { session: { learning: } }
        assert_response :ok
      end
    end

    get api_v1_study_sessions_path
    assert_equal [ "Filas e backpressure", "Replicação síncrona" ], json["data"].map { |s| s["learning"] }
    assert_equal 2, json.dig("meta", "total")

    get api_v1_study_sessions_path, params: { q: "backpres" }
    assert_equal 1, json["data"].size
    id = json["data"].first["id"]

    patch api_v1_study_session_path(id), as: :json, params: { session: { learning: "Filas com backpressure", rating: 3 } }
    assert_response :ok
    assert_equal [ "Filas com backpressure", 3 ], json.values_at("learning", "rating")

    delete api_v1_study_session_path(id), as: :json
    assert_response :no_content
    get api_v1_study_session_path(id)
    assert_response :not_found
  end

  test "trilha: edita, reordena e apaga temas e materiais" do
    a = create_topic(name: "A")
    b = create_topic(name: "B", weekdays: [ 1, 3 ])
    assert_equal [ 1, 3 ], b["weekdays"]

    patch api_v1_study_topic_path(a["id"]), as: :json, params: { topic: { focus: "Trade-offs", weekdays: [ 5 ] } }
    assert_response :ok
    assert_equal [ "Trade-offs", [ 5 ] ], json.values_at("focus", "weekdays")

    post api_v1_study_topics_path, as: :json, params: { topic: { name: "a" } }
    assert_response :unprocessable_entity

    post move_api_v1_study_topic_path(b["id"]), as: :json, params: { direction: "up" }
    assert_equal [ "B", "A" ], json["data"].map { |t| t["name"] }

    first = create_item(a["id"], title: "Primeiro")
    second = create_item(a["id"], title: "Segundo", url: "https://exemplo.com")
    post move_api_v1_study_item_path(second["id"]), as: :json, params: { direction: "up" }
    assert_equal [ "Segundo", "Primeiro" ], json["data"].map { |i| i["title"] }

    patch api_v1_study_item_path(first["id"]), as: :json, params: { item: { done: true } }
    assert json["done_at"]
    patch api_v1_study_item_path(first["id"]), as: :json, params: { item: { url: "ftp://x" } }
    assert_response :unprocessable_entity

    delete api_v1_study_item_path(second["id"]), as: :json
    assert_response :no_content
    delete api_v1_study_topic_path(a["id"]), as: :json
    assert_response :no_content
    get api_v1_study_topics_path
    assert_equal [ "B" ], json["data"].map { |t| t["name"] }
  end

  test "configurações: lê, altera e valida" do
    get api_v1_study_settings_path
    assert_equal 30, json["daily_minutes"]

    patch api_v1_study_settings_path, as: :json, params: { settings: { daily_minutes: 45, count_weekends: true } }
    assert_response :ok
    assert_equal [ 45, true ], json.values_at("daily_minutes", "count_weekends")

    patch api_v1_study_settings_path, as: :json, params: { settings: { daily_minutes: 1 } }
    assert_response :unprocessable_entity
  end
end

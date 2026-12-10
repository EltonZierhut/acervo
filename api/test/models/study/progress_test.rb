require "test_helper"

module Study
  class ProgressTest < ActiveSupport::TestCase
    # 2026-12-10 é quinta-feira.
    THURSDAY = Date.new(2026, 12, 10)

    setup do
      @topic = Topic.create!(name: "Arquitetura")
      @settings = Setting.current
    end

    def studied(date, minutes: 30)
      start = date.in_time_zone.change(hour: 9)
      Session.start!(topic: @topic, date:, now: start).finish!(learning: "ok", now: start + minutes.minutes)
    end

    def progress(date = THURSDAY)
      Progress.new(date:, settings: @settings.reload)
    end

    test "sem sessões: tudo zerado e folgas cheias" do
      assert_equal({ streak: 0, week_done: 0, week_goal: 5, free_days_left: 2, min_minutes: 20 }, progress.to_h)
    end

    test "conta dias seguidos e hoje ainda sem estudo não quebra" do
      studied(THURSDAY - 1)
      studied(THURSDAY - 2)
      assert_equal 2, progress.streak
      studied(THURSDAY)
      assert_equal 3, progress.streak
    end

    test "dia útil sem estudo quebra" do
      studied(THURSDAY - 1)
      studied(THURSDAY - 3) # segunda; terça sem estudo
      assert_equal 1, progress.streak
    end

    test "fim de semana sem estudo não quebra e com estudo soma" do
      monday = Date.new(2026, 12, 7)
      studied(monday)
      studied(monday - 3) # sexta
      assert_equal 2, progress(monday).streak
      studied(monday - 1) # domingo
      assert_equal 3, progress(monday).streak
    end

    test "com fins de semana exigidos, sábado sem estudo quebra" do
      @settings.update!(count_weekends: true)
      monday = Date.new(2026, 12, 7)
      studied(monday)
      studied(monday - 1)
      studied(monday - 3)
      assert_equal 2, progress(monday).streak
    end

    test "folga não quebra nem soma; pulo sem folga quebra" do
      studied(THURSDAY - 2)
      Session.skip!(free_day: true, date: THURSDAY - 1)
      assert_equal 1, progress.streak

      Session.find_by(study_date: THURSDAY - 1).update!(free_day: false)
      assert_equal 0, progress.streak
    end

    test "sessão abaixo do mínimo não conta" do
      studied(THURSDAY - 1, minutes: 10)
      assert_equal 0, progress.streak
      @settings.update!(daily_minutes: 10)
      assert_equal 1, progress.streak
    end

    test "semana vai de segunda a hoje" do
      studied(Date.new(2026, 12, 6)) # domingo da semana anterior
      studied(Date.new(2026, 12, 7))
      studied(Date.new(2026, 12, 9), minutes: 5)
      studied(THURSDAY)
      assert_equal 2, progress.week_done
    end

    test "folgas por mês têm limite" do
      Session.skip!(free_day: true, date: Date.new(2026, 12, 1))
      Session.skip!(free_day: true, date: Date.new(2026, 12, 2))
      assert_equal 0, progress.free_days_left
      assert_raises(ActiveRecord::RecordInvalid) { Session.skip!(free_day: true, date: THURSDAY) }
      assert Session.skip!(free_day: false, date: THURSDAY).skipped?
      assert_equal 2, progress(Date.new(2027, 1, 5)).free_days_left
    end

    test "sugestão: tema do dia estudado há mais tempo, com o primeiro material pendente" do
      Topic.create!(name: "Fora do dia", weekdays: [ 1 ])
      a = Topic.create!(name: "A", weekdays: [ 4 ])
      b = Topic.create!(name: "B", weekdays: [ 4 ])
      item = b.items.create!(title: "Livro")
      Session.start!(topic: a, date: THURSDAY - 7)

      result = Suggestion.new(date: THURSDAY).call
      assert_equal [ b, item ], [ result.topic, result.item ]

      Session.start!(topic: b, date: THURSDAY - 1)
      assert_equal a, Suggestion.new(date: THURSDAY).call.topic
      assert_nil Suggestion.new(date: THURSDAY + 2).call # sábado sem tema
    end
  end
end

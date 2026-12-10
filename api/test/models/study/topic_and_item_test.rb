require "test_helper"

module Study
  class TopicAndItemTest < ActiveSupport::TestCase
    test "tema: nome único sem diferenciar maiúsculas, dias de 0 a 6 sem repetição e posição no fim" do
      a = Topic.create!(name: "Escrita técnica", weekdays: [ "2", 2, 4 ])
      b = Topic.create!(name: "Arquitetura")
      assert_equal [ 2, 4 ], a.weekdays
      assert_equal [ 1, 2 ], [ a.position, b.position ]
      assert_not Topic.new(name: "escrita técnica").valid?
      assert_not Topic.new(name: "x", weekdays: [ 7 ]).valid?
      assert_not Topic.new(name: "").valid?
    end

    test "tema: sobe e desce na trilha" do
      a = Topic.create!(name: "A")
      b = Topic.create!(name: "B")
      assert b.move!("up")
      assert_equal [ b, a ], Topic.ordered.to_a
      assert_not b.reload.move!("up")
    end

    test "material: valida tipo, título e link; entra no fim da fila e sai dela ao concluir" do
      topic = Topic.create!(name: "A")
      first = topic.items.create!(title: "Cap. 1", kind: "book", url: "https://exemplo.com/livro")
      second = topic.items.create!(title: "Cap. 2", kind: "book")
      assert_equal [ 1, 2 ], [ first.position, second.position ]
      assert_equal first, topic.next_item

      first.update!(done: true)
      assert first.done?
      assert_equal second, topic.reload.next_item
      first.update!(done: false)
      assert_equal first, topic.reload.next_item

      assert_not topic.items.new(title: "x", kind: "podcast").valid?
      assert_not topic.items.new(title: "x", url: "javascript:alert(1)").valid?
      assert_not topic.items.new(title: "").valid?
    end

    test "material: sobe e desce entre os pendentes" do
      topic = Topic.create!(name: "A")
      a = topic.items.create!(title: "a")
      b = topic.items.create!(title: "b")
      assert b.move!("up")
      assert_equal [ b, a ], topic.items.pending.to_a
      assert_not b.reload.move!("up")
    end

    test "apagar o tema apaga os materiais e mantém as sessões com o nome do tema" do
      topic = Topic.create!(name: "Liderança")
      item = topic.items.create!(title: "Livro")
      session = Session.start!(topic:, date: Date.new(2026, 12, 9))
      topic.destroy!
      assert_not Item.exists?(item.id)
      session.reload
      assert_nil session.topic_id
      assert_nil session.item_id
      assert_equal [ "Liderança", "Livro" ], [ session.topic_name, session.item_title ]
    end

    test "trilha inicial: cinco temas, um por dia útil, com um material cada; só quando não há temas" do
      topics = DefaultTrack.create!
      assert_equal 5, topics.size
      assert_equal [ [ 1 ], [ 2 ], [ 3 ], [ 4 ], [ 5 ] ], Topic.ordered.map(&:weekdays)
      assert(Topic.all.all? { |t| t.items.count == 1 })
      assert_nil DefaultTrack.create!
      assert_equal 5, Topic.count
    end
  end
end

require "test_helper"

module Study
  class SessionTest < ActiveSupport::TestCase
    setup do
      @topic = Topic.create!(name: "Arquitetura", weekdays: [ 4 ])
      @item = @topic.items.create!(title: "Designing Data-Intensive Applications, cap. 1")
    end

    test "dia de estudo vira às 4h" do
      assert_equal Date.new(2026, 12, 9), StudyDay.today(Time.zone.local(2026, 12, 10, 3, 59))
      assert_equal Date.new(2026, 12, 10), StudyDay.today(Time.zone.local(2026, 12, 10, 4, 0))
    end

    test "começar usa o primeiro material pendente e guarda nome e título" do
      session = Session.start!(topic: @topic, now: Time.zone.local(2026, 12, 10, 9))
      assert session.in_progress?
      assert session.running?
      assert_equal [ @item, "Arquitetura", @item.title ], [ session.item, session.topic_name, session.item_title ]
    end

    test "uma sessão por dia; a pulada dá lugar à sessão de estudo" do
      date = Date.new(2026, 12, 10)
      Session.skip!(free_day: false, date:)
      session = Session.start!(topic: @topic, date:)
      assert_equal 1, Session.where(study_date: date).count
      assert session.in_progress?

      assert_raises(ActiveRecord::RecordInvalid) { Session.start!(topic: @topic, date:) }
      assert_raises(ActiveRecord::RecordInvalid) { Session.skip!(free_day: false, date:) }
    end

    test "timer: pausa e retoma sem contar o tempo pausado" do
      t0 = Time.zone.local(2026, 12, 10, 9)
      session = Session.start!(topic: @topic, date: t0.to_date, now: t0)
      session.pause!(t0 + 10.minutes)
      assert_equal 600, session.elapsed_seconds
      assert_not session.running?
      assert_equal 600, session.seconds_studied(t0 + 1.hour)

      session.resume!(t0 + 30.minutes)
      assert_equal 900, session.seconds_studied(t0 + 35.minutes)
      session.pause!(t0 + 35.minutes)
      session.pause!(t0 + 50.minutes) # pausar de novo não muda nada
      assert_equal 900, session.elapsed_seconds
    end

    test "encerrar exige aprendizado, aceita nota e conclui o material" do
      t0 = Time.zone.local(2026, 12, 10, 9)
      session = Session.start!(topic: @topic, date: t0.to_date, now: t0)
      assert_raises(ActiveRecord::RecordInvalid) { session.finish!(learning: " ", now: t0 + 30.minutes) }

      session.reload.finish!(learning: "Replicação líder-seguidor", rating: 4, item_done: "1", now: t0 + 31.minutes)
      session.reload
      assert session.done?
      assert_equal [ 31 * 60, 4 ], [ session.elapsed_seconds, session.rating ]
      assert @item.reload.done?
      assert session.counts?(20)
      assert_raises(ActiveRecord::RecordInvalid) { session.finish!(learning: "de novo") }
    end

    test "troca o material só por outro pendente do mesmo tema e só em andamento" do
      other = @topic.items.create!(title: "Cap. 2")
      foreign = Topic.create!(name: "Outro").items.create!(title: "x")
      t0 = Time.zone.local(2026, 12, 10, 9)
      session = Session.start!(topic: @topic, date: t0.to_date, now: t0)

      session.change_item!(other)
      assert_equal [ other, "Cap. 2" ], [ session.reload.item, session.item_title ]
      assert_raises(ActiveRecord::RecordInvalid) { session.change_item!(foreign) }

      @item.update!(done: true)
      assert_raises(ActiveRecord::RecordInvalid) { session.reload.change_item!(@item) }

      session.reload.finish!(learning: "ok", now: t0 + 30.minutes)
      @item.update!(done: false)
      assert_raises(ActiveRecord::RecordInvalid) { session.change_item!(@item) }
    end

    test "nota fora de 1 a 5 é recusada" do
      session = Session.start!(topic: @topic, date: Date.new(2026, 12, 10))
      session.rating = 6
      assert_not session.valid?
    end

    test "sessão curta não conta para a sequência" do
      t0 = Time.zone.local(2026, 12, 10, 9)
      session = Session.start!(topic: @topic, date: t0.to_date, now: t0)
      session.finish!(learning: "pouco", now: t0 + 19.minutes)
      assert_not session.counts?(20)
      assert session.counts?(15)
    end

    test "busca no aprendizado, no tema e no material" do
      date = Date.new(2026, 12, 1)
      a = Session.start!(topic: @topic, date:)
      a.finish!(learning: "Consistência eventual com CRDTs")
      other = Topic.create!(name: "Escrita")
      b = Session.start!(topic: other, date: date + 1)
      b.finish!(learning: "Estrutura de um ADR")
      assert_equal [ a ], Session.search("CRDTs").to_a
      assert_equal [ b ], Session.search("escri").to_a
    end
  end
end

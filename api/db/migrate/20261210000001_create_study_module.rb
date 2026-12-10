# Módulo Estudos: rotina diária de estudo com trilha, fila de materiais e sessão do dia (spec 011).
class CreateStudyModule < ActiveRecord::Migration[8.0]
  def change
    create_table :study_topics do |t|
      t.string :name, null: false
      t.text :focus
      t.integer :weekdays, array: true, null: false, default: []
      t.integer :position, null: false
      t.timestamps
      t.check_constraint "weekdays <@ ARRAY[0, 1, 2, 3, 4, 5, 6]", name: "study_topics_weekdays_valid"
    end
    add_index :study_topics, "lower(name)", unique: true, name: "index_study_topics_on_lower_name"

    create_table :study_items do |t|
      t.references :topic, null: false, index: false, foreign_key: { to_table: :study_topics, on_delete: :cascade }
      t.string :kind, null: false, default: "article"
      t.string :title, null: false
      t.string :url
      t.text :exercise
      t.text :closing_question
      t.integer :position, null: false
      t.datetime :done_at
      t.virtual :searchable, type: :tsvector, stored: true, as: <<~SQL.squish
        setweight(to_tsvector('simple', coalesce(title, '')), 'A') ||
        setweight(to_tsvector('simple', coalesce(exercise, '')), 'B') ||
        setweight(to_tsvector('simple', coalesce(closing_question, '')), 'B')
      SQL
      t.timestamps
      t.check_constraint "kind IN ('book', 'article', 'video', 'course', 'exercise', 'real_case', 'other')",
                         name: "study_items_kind_valid"
    end
    add_index :study_items, %i[topic_id position]
    add_index :study_items, :searchable, using: :gin

    create_table :study_sessions do |t|
      t.date :study_date, null: false
      t.references :topic, foreign_key: { to_table: :study_topics, on_delete: :nullify }
      t.references :item, foreign_key: { to_table: :study_items, on_delete: :nullify }
      t.string :topic_name
      t.string :item_title
      t.string :status, null: false, default: "in_progress"
      t.integer :elapsed_seconds, null: false, default: 0
      t.datetime :running_since
      t.datetime :finished_at
      t.text :learning
      t.integer :rating
      t.boolean :free_day, null: false, default: false
      t.virtual :searchable, type: :tsvector, stored: true, as: <<~SQL.squish
        setweight(to_tsvector('simple', coalesce(learning, '')), 'A') ||
        setweight(to_tsvector('simple', coalesce(topic_name, '')), 'B') ||
        setweight(to_tsvector('simple', coalesce(item_title, '')), 'B')
      SQL
      t.timestamps
      t.check_constraint "status IN ('in_progress', 'done', 'skipped')", name: "study_sessions_status_valid"
      t.check_constraint "elapsed_seconds >= 0", name: "study_sessions_elapsed_seconds_positive"
      t.check_constraint "rating IS NULL OR rating BETWEEN 1 AND 5", name: "study_sessions_rating_range"
    end
    add_index :study_sessions, :study_date, unique: true
    add_index :study_sessions, :searchable, using: :gin

    create_table :study_settings do |t|
      t.integer :daily_minutes, null: false, default: 30
      t.integer :weekly_goal, null: false, default: 5
      t.boolean :count_weekends, null: false, default: false
      t.integer :free_days_per_month, null: false, default: 2
      t.timestamps
      t.check_constraint "daily_minutes BETWEEN 5 AND 240", name: "study_settings_daily_minutes_range"
      t.check_constraint "weekly_goal BETWEEN 1 AND 7", name: "study_settings_weekly_goal_range"
      t.check_constraint "free_days_per_month BETWEEN 0 AND 10", name: "study_settings_free_days_range"
    end
  end
end

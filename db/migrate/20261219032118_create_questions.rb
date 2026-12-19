class CreateQuestions < ActiveRecord::Migration[8.1]
  def change
    create_table :questions do |t|
      t.references :author, null: false, foreign_key: { to_table: :users }
      t.string :title, null: false
      t.string :source_url, null: false
      t.datetime :locks_at, null: false

      t.timestamps
    end

    create_table :answer_options do |t|
      t.references :question, null: false, foreign_key: true
      t.string :label, null: false
    end

    add_reference :questions, :result_option, foreign_key: { to_table: :answer_options }

    create_table :picks do |t|
      t.references :user, null: false, foreign_key: true
      t.references :question, null: false, foreign_key: true, index: false
      t.references :answer_option, null: false, foreign_key: true
      t.index [ :question_id, :user_id ], unique: true

      t.timestamps
    end
  end
end

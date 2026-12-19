# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_19_174900) do
  create_table "answer_options", force: :cascade do |t|
    t.integer "question_id", null: false
    t.string "label", null: false
    t.index ["question_id"], name: "index_answer_options_on_question_id"
  end

  create_table "invitations", force: :cascade do |t|
    t.integer "user_id"
    t.datetime "expires_at", null: false
    t.datetime "revoked_at"
    t.datetime "used_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_invitations_on_user_id"
  end

  create_table "picks", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "question_id", null: false
    t.integer "answer_option_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["answer_option_id"], name: "index_picks_on_answer_option_id"
    t.index ["question_id", "user_id"], name: "index_picks_on_question_id_and_user_id", unique: true
    t.index ["user_id"], name: "index_picks_on_user_id"
  end

  create_table "questions", force: :cascade do |t|
    t.integer "author_id", null: false
    t.string "title", null: false
    t.string "source_url", null: false
    t.datetime "locks_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "result_option_id"
    t.datetime "cancelled_at"
    t.string "cancellation_reason"
    t.integer "revision", default: 0, null: false
    t.text "result_rule"
    t.datetime "archived_at"
    t.index ["author_id"], name: "index_questions_on_author_id"
    t.index ["result_option_id"], name: "index_questions_on_result_option_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email_address"
    t.string "password_digest"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "nickname"
    t.string "nickname_key"
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
    t.index ["nickname_key"], name: "index_users_on_nickname_key", unique: true
    t.check_constraint "(email_address IS NULL) = (password_digest IS NULL)", name: "users_credentials_pair"
  end

  add_foreign_key "answer_options", "questions"
  add_foreign_key "invitations", "users"
  add_foreign_key "picks", "answer_options"
  add_foreign_key "picks", "questions"
  add_foreign_key "picks", "users"
  add_foreign_key "questions", "answer_options", column: "result_option_id"
  add_foreign_key "questions", "users", column: "author_id"
  add_foreign_key "sessions", "users"
end

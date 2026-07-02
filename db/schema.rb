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

ActiveRecord::Schema[7.1].define(version: 2026_07_01_000001) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "news_campaigns", force: :cascade do |t|
    t.bigint "newsletter_id", null: false
    t.string "status", default: "pending", null: false
    t.integer "total_users"
    t.integer "processed_users", default: 0, null: false
    t.datetime "started_at"
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["newsletter_id"], name: "index_news_campaigns_on_newsletter_id"
    t.index ["status"], name: "index_news_campaigns_on_status"
  end

  create_table "news_recipients", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "news_campaign_id", null: false
    t.string "status", default: "pending", null: false
    t.datetime "sent_at"
    t.text "error_message"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["news_campaign_id", "user_id"], name: "index_news_recipients_on_campaign_and_user", unique: true
    t.index ["news_campaign_id"], name: "index_news_recipients_on_news_campaign_id"
    t.index ["status"], name: "index_news_recipients_on_status"
    t.index ["user_id"], name: "index_news_recipients_on_user_id"
  end

  create_table "newsletters", force: :cascade do |t|
    t.string "title"
    t.text "content"
    t.string "url"
    t.string "image_url"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "published", default: false, null: false
    t.datetime "published_at"
  end

  create_table "users", force: :cascade do |t|
    t.string "name"
    t.string "username"
    t.string "email"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  add_foreign_key "news_campaigns", "newsletters"
  add_foreign_key "news_recipients", "news_campaigns"
  add_foreign_key "news_recipients", "users"
end

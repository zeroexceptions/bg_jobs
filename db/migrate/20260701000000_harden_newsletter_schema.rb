class HardenNewsletterSchema < ActiveRecord::Migration[7.1]
  def change
    # Campaign status / progress defaults so rows are never in a null state.
    change_column_default :news_campaigns, :status, from: nil, to: "pending"
    change_column_default :news_campaigns, :processed_users, from: nil, to: 0
    change_column_null    :news_campaigns, :status, false, "pending"
    change_column_null    :news_campaigns, :processed_users, false, 0

    change_column_default :news_recipients, :status, from: nil, to: "pending"
    change_column_null    :news_recipients, :status, false, "pending"

    add_index :news_campaigns, :status
    add_index :news_recipients, :status

    # A campaign can address each user at most once. Backs the uniqueness
    # validation and makes duplicate sends impossible at the DB level.
    add_index :news_recipients, [:news_campaign_id, :user_id],
              unique: true, name: "index_news_recipients_on_campaign_and_user"
  end
end

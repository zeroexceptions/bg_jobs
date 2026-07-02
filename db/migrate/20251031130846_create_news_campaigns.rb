class CreateNewsCampaigns < ActiveRecord::Migration[7.1]
  def change
    create_table :news_campaigns do |t|
      t.references :newsletter, null: false, foreign_key: true
      t.string :status
      t.integer :total_users
      t.integer :processed_users
      t.datetime :started_at
      t.datetime :completed_at

      t.timestamps
    end
  end
end

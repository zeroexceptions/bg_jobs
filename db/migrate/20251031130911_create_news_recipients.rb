class CreateNewsRecipients < ActiveRecord::Migration[7.1]
  def change
    create_table :news_recipients do |t|
      t.references :user, null: false, foreign_key: true
      t.references :news_campaign, null: false, foreign_key: true
      t.string :status
      t.datetime :sent_at
      t.text :error_message

      t.timestamps
    end
  end
end

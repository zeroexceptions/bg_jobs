class AddPublishedToNewsletters < ActiveRecord::Migration[7.1]
  def change
    add_column :newsletters, :published, :boolean, default: false, null: false
    add_column :newsletters, :published_at, :datetime
  end
end

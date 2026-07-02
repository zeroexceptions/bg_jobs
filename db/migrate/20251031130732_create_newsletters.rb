class CreateNewsletters < ActiveRecord::Migration[7.1]
  def change
    create_table :newsletters do |t|
      t.string :title
      t.text :content
      t.string :url
      t.string :image_url

      t.timestamps
    end
  end
end

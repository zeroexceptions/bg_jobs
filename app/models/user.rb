class User < ApplicationRecord
  has_many :news_recipients
  has_many :news_campaigns, through: :news_recipients


  validates :email, presence: true, uniqueness: { case_sensitive: false }
  validates :username, presence: true
  validates :name, presence: true
end

class NewsCampaign < ApplicationRecord
  belongs_to :newsletter
  has_many :news_recipients, dependent: :destroy
  has_many :users, through: :news_recipients

  enum status: { pending: "pending", processing: "processing", completed: "completed", failed: "failed" },
       _default: "pending"

  def percentage_complete
    return 0.0 if total_users.to_i.zero?

    (processed_users.to_f / total_users * 100).round(2)
  end
end

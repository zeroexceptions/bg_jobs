class NewsRecipient < ApplicationRecord
  belongs_to :user
  belongs_to :news_campaign

  enum status: { pending: "pending", sent: "sent", failed: "failed" }, _default: "pending"

  # Backed by a unique DB index on (news_campaign_id, user_id) so a campaign
  # can never address the same user twice, even under concurrent enqueues.
  validates :user_id, uniqueness: { scope: :news_campaign_id }
end

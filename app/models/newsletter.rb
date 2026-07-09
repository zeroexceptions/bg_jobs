class Newsletter < ApplicationRecord
  has_many :news_campaigns, dependent: :destroy

  validates :title, presence: true

  scope :published, -> { where(published: true) }
  scope :drafts,    -> { where(published: false) }

  # Marks the newsletter published and starts a send. This is the user-facing
  # action behind the "Publish" button. Idempotent: publishing an already
  # published newsletter is a no-op so a double click can't send twice.
  def publish!
    return false if published?

    update!(published: true, published_at: Time.current)
    deliver!
  end

  # Explicitly kicks off a send. Returns the created campaign so callers can
  # track progress. Sending is intentionally NOT triggered by an after_commit
  # callback: creating a Newsletter (in seeds, the console, imports or tests)
  # must never blast the entire user base as a side effect.
  def deliver!
    Rails.logger.info "Delivering newsletter #{id}"
    campaign = news_campaigns.create!(status: :pending, processed_users: 0)
    # Enqueue with a 2-minute delay: Sidekiq holds the job in its scheduled set
    # and moves it to the queue once the delay elapses.
    NewsletterCampaignJob.perform_in(1.minutes, campaign.id)
    GuestsCleanupJob.perform_in(2.minutes)
    campaign
  end
end

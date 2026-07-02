class NewsletterDeliveryJob
  include Sidekiq::Job

  # retry: 5 lets Sidekiq retry transient SMTP failures with exponential
  # backoff. The recipient stays `pending` across retries; it is only marked
  # `failed` once retries are exhausted (see sidekiq_retries_exhausted below).
  sidekiq_options queue: :default, retry: 5

  ERROR_MESSAGE_LIMIT = 1_000

  def perform(recipient_id)
    recipient = NewsRecipient.find(recipient_id)

    # Idempotency guard: only a pending recipient is ever delivered. This makes
    # duplicate enqueues and Sidekiq retries-after-success safe no-ops.
    return unless recipient.pending?

    newsletter = recipient.news_campaign.newsletter
    NewsletterMailer.send_newsletter(recipient.user, newsletter).deliver_now

    recipient.update!(status: :sent, sent_at: Time.current)
    self.class.advance_campaign(recipient.news_campaign)
  rescue ActiveRecord::RecordNotFound
    # Recipient (or its associations) was deleted; nothing to deliver.
  end

  # Invoked by Sidekiq after the final retry fails. Records the permanent
  # failure and still advances the campaign so it can reach `completed`.
  sidekiq_retries_exhausted do |job, ex|
    recipient = NewsRecipient.find_by(id: job["args"].first)
    next if recipient.nil? || !recipient.pending?

    recipient.update!(status: :failed, error_message: ex.message.to_s.truncate(ERROR_MESSAGE_LIMIT))
    advance_campaign(recipient.news_campaign)
  end

  # Atomically bumps the processed counter (UPDATE ... SET x = x + 1, so no lost
  # updates under concurrency) and marks the campaign complete once every
  # recipient has reached a terminal state.
  def self.advance_campaign(campaign)
    NewsCampaign.increment_counter(:processed_users, campaign.id)
    campaign.reload

    return if campaign.completed?
    return unless campaign.processed_users >= campaign.total_users.to_i

    campaign.update!(status: :completed, completed_at: Time.current)
  end
end

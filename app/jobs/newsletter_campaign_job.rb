class NewsletterCampaignJob
  include Sidekiq::Job

  sidekiq_options queue: :default, retry: 3

  BATCH_SIZE = 1_000

  # Orchestrator. Owns an already-created NewsCampaign and fans out one
  # NewsletterDeliveryJob per user. Safe to retry: recipients are created with
  # find_or_create_by! (guarded by a unique index) and each delivery job is a
  # no-op for a recipient that is no longer pending, so a retry never produces
  # duplicate rows or duplicate emails.
  def perform(campaign_id)
    campaign = NewsCampaign.find(campaign_id)
    return if campaign.completed? || campaign.failed?

    total = User.count

    # total_users is set BEFORE any delivery job is enqueued so that the
    # completion check in NewsletterDeliveryJob can never fire prematurely.
    campaign.update!(
      status:      :processing,
      started_at:  campaign.started_at || Time.current,
      total_users: total
    )

    if total.zero?
      campaign.update!(status: :completed, completed_at: Time.current)
      return
    end

    User.find_each(batch_size: BATCH_SIZE) do |user|
      recipient = campaign.news_recipients.find_or_create_by!(user_id: user.id) do |r|
        r.status = :pending
      end

      NewsletterDeliveryJob.perform_async(recipient.id)
    end
  rescue ActiveRecord::RecordNotFound
    Rails.logger.error("NewsletterCampaignJob: campaign #{campaign_id} no longer exists")
  end
end

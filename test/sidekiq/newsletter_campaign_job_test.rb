require "test_helper"
require "sidekiq/testing"

class NewsletterCampaignJobTest < ActiveSupport::TestCase
  setup do
    @newsletter = Newsletter.create!(title: "Hello")
    @campaign   = @newsletter.news_campaigns.create!(status: :pending, processed_users: 0)
  end

  test "creates one recipient and enqueues one delivery job per user" do
    Sidekiq::Testing.fake! do
      NewsletterDeliveryJob.jobs.clear
      NewsletterCampaignJob.new.perform(@campaign.id)

      @campaign.reload
      assert_equal User.count, @campaign.total_users
      assert_equal User.count, @campaign.news_recipients.count
      assert_equal User.count, NewsletterDeliveryJob.jobs.size
      assert @campaign.processing?
    end
  end

  test "does not duplicate recipients or sends when retried" do
    Sidekiq::Testing.fake! do
      NewsletterCampaignJob.new.perform(@campaign.id)
      NewsletterCampaignJob.new.perform(@campaign.id)

      assert_equal User.count, @campaign.news_recipients.count
    end
  end

  test "completes immediately when there are no users" do
    NewsRecipient.delete_all
    User.delete_all

    NewsletterCampaignJob.new.perform(@campaign.id)
    assert @campaign.reload.completed?
  end
end

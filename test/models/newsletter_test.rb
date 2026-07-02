require "test_helper"
require "sidekiq/testing"

class NewsletterTest < ActiveSupport::TestCase
  test "requires a title" do
    assert_not Newsletter.new.valid?
  end

  test "deliver! creates a pending campaign and enqueues the orchestrator" do
    newsletter = Newsletter.create!(title: "Hello")

    Sidekiq::Testing.fake! do
      NewsletterCampaignJob.jobs.clear
      campaign = newsletter.deliver!

      assert campaign.pending?
      assert_equal 1, NewsletterCampaignJob.jobs.size
      assert_equal campaign.id, NewsletterCampaignJob.jobs.first["args"].first
    end
  end

  test "merely creating a newsletter never enqueues a send" do
    Sidekiq::Testing.fake! do
      NewsletterCampaignJob.jobs.clear
      Newsletter.create!(title: "Hello")

      assert_equal 0, NewsletterCampaignJob.jobs.size
    end
  end

  test "publish! marks published and starts a send" do
    newsletter = Newsletter.create!(title: "Hello")

    Sidekiq::Testing.fake! do
      NewsletterCampaignJob.jobs.clear
      newsletter.publish!

      assert newsletter.reload.published?
      assert_not_nil newsletter.published_at
      assert_equal 1, NewsletterCampaignJob.jobs.size
    end
  end

  test "publish! is a no-op once already published" do
    newsletter = Newsletter.create!(title: "Hello")
    newsletter.publish!

    Sidekiq::Testing.fake! do
      NewsletterCampaignJob.jobs.clear
      assert_equal false, newsletter.publish!
      assert_equal 0, NewsletterCampaignJob.jobs.size
    end
  end
end

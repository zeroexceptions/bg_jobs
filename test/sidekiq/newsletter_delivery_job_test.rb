require "test_helper"
require "sidekiq/testing"

class NewsletterDeliveryJobTest < ActiveSupport::TestCase
  setup do
    ActionMailer::Base.deliveries.clear
    @user       = User.create!(name: "Jane", username: "jane_d", email: "jane_d@example.com")
    @newsletter = Newsletter.create!(title: "Hello")
    @campaign   = @newsletter.news_campaigns.create!(status: :processing, total_users: 1, processed_users: 0)
    @recipient  = @campaign.news_recipients.create!(user: @user, status: :pending)
  end

  test "delivers the email and marks the recipient sent" do
    NewsletterDeliveryJob.new.perform(@recipient.id)

    assert_equal 1, ActionMailer::Base.deliveries.size
    assert @recipient.reload.sent?
    assert_not_nil @recipient.sent_at
  end

  test "advances and completes the campaign once all recipients are processed" do
    NewsletterDeliveryJob.new.perform(@recipient.id)

    @campaign.reload
    assert_equal 1, @campaign.processed_users
    assert @campaign.completed?
    assert_not_nil @campaign.completed_at
  end

  test "is a no-op for an already-sent recipient (retry / duplicate safe)" do
    NewsletterDeliveryJob.new.perform(@recipient.id)
    NewsletterDeliveryJob.new.perform(@recipient.id)

    assert_equal 1, ActionMailer::Base.deliveries.size
    assert_equal 1, @campaign.reload.processed_users
  end
end

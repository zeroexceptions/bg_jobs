require "test_helper"

class NewsRecipientTest < ActiveSupport::TestCase
  setup do
    @user       = User.create!(name: "Carol", username: "carol", email: "carol@example.com")
    @newsletter = Newsletter.create!(title: "Hello")
    @campaign   = @newsletter.news_campaigns.create!
  end

  test "the same user cannot be added to a campaign twice" do
    @campaign.news_recipients.create!(user: @user)
    duplicate = @campaign.news_recipients.build(user: @user)

    assert_not duplicate.valid?
  end

  test "defaults to pending" do
    recipient = @campaign.news_recipients.create!(user: @user)
    assert recipient.pending?
  end
end

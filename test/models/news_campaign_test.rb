require "test_helper"

class NewsCampaignTest < ActiveSupport::TestCase
  test "percentage_complete is 0 when there are no users" do
    campaign = NewsCampaign.new(total_users: 0, processed_users: 0)
    assert_equal 0.0, campaign.percentage_complete
  end

  test "percentage_complete reports progress" do
    campaign = NewsCampaign.new(total_users: 4, processed_users: 1)
    assert_equal 25.0, campaign.percentage_complete
  end
end

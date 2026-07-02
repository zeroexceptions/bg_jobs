require "test_helper"

class NewsletterMailerTest < ActionMailer::TestCase
  test "send_newsletter sets recipient, subject and body" do
    user       = User.new(name: "Jane", email: "jane@example.com")
    newsletter = Newsletter.new(title: "Big News", content: "Lots happened.")

    mail = NewsletterMailer.send_newsletter(user, newsletter)

    assert_equal ["jane@example.com"], mail.to
    assert_match "Big News", mail.subject
    assert_match "Lots happened.", mail.body.encoded
    assert_match "Jane", mail.body.encoded
  end
end

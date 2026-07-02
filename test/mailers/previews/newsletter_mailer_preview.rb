# Preview all emails at http://localhost:3000/rails/mailers/newsletter_mailer
class NewsletterMailerPreview < ActionMailer::Preview
  def send_newsletter
    user       = User.first || User.new(name: "Jane Doe", email: "jane@example.com")
    newsletter = Newsletter.first || Newsletter.new(title: "Sample Newsletter", content: "Hello, world!")

    NewsletterMailer.send_newsletter(user, newsletter)
  end
end

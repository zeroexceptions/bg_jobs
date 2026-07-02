class NewsletterMailer < ApplicationMailer
  # Resolved per-delivery (a lambda) rather than once at class-load time, so the
  # sender address is correct even if the process boots before ENV is populated.
  default from: -> { ENV["GMAIL_USERNAME"] }

  def send_newsletter(user, newsletter)
    @user = user
    @newsletter = newsletter

    mail(
      to: @user.email,
      subject: "📰 #{newsletter.title}"
    )
  end
end
class NewslettersController < ApplicationController
  def index
    @newsletters = Newsletter.order(created_at: :desc)
  end

  def show
    @newsletter = Newsletter.find(params[:id])
    @campaign = @newsletter.news_campaigns.order(created_at: :desc).first
  end

  def new
    @newsletter = Newsletter.new
  end

  def create
    @newsletter = Newsletter.new(newsletter_params)

    if @newsletter.save
      redirect_to @newsletter, notice: "Newsletter created. Review it below, then publish to email all users."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def publish
    @newsletter = Newsletter.find(params[:id])

    if @newsletter.published?
      redirect_to @newsletter, alert: "This newsletter has already been published."
    else
      @newsletter.publish!
      redirect_to @newsletter, notice: "Publishing! Emails are being sent to all users."
    end
  end

  def delete
    @newsletter = Newsletter.find(params[:id])
    @newsletter.destroy
    redirect_to newsletters_path, notice: "Newsletter deleted."
  end

  private

  def newsletter_params
    params.require(:newsletter).permit(:title, :content, :url, :image_url)
  end
end

# app/jobs/job3.rb
class Job3 < ApplicationJob
  queue_as :default

  def perform
    Rails.logger.info "🚀 JOB 3 executed at #{Time.current}"
    puts "JOB 3: All systems go at #{Time.current.strftime('%H:%M:%S')}"
  end
end
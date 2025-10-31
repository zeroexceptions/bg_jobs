# app/jobs/job2.rb
class Job2 < ApplicationJob
  queue_as :default

  def perform
    Rails.logger.info "🔧 JOB 2 executed at #{Time.current}"
    puts "JOB 2: Processing at #{Time.current.strftime('%H:%M:%S')}"
  end
end
# app/jobs/job1.rb
class Job1 < ApplicationJob
  queue_as :default

  def perform
    Rails.logger.info "🎯 JOB 1 executed at #{Time.current}"
    puts "JOB 1: Hello from Job 1 at #{Time.current.strftime('%H:%M:%S')}"
  end
end
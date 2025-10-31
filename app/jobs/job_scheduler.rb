# app/jobs/job_scheduler.rb
class JobScheduler < ApplicationJob
  queue_as :default

  def perform
    # Run all three jobs
    Job1.perform_later
    Job2.perform_later
    Job3.perform_later

    puts "✅ All 3 jobs completed at #{Time.current.strftime('%H:%M:%S')}"

    # Schedule next run in 1 minute
    JobScheduler.set(wait: 1.minute).perform_later
  end
end
# DEMO: a one-shot *delayed* job.
#
# Enqueue it to run once, after a delay:
#   DelayedGreetingJob.perform_in(1.minute, "Haider")   # runs ~1 min from now
#   DelayedGreetingJob.perform_at(1.hour.from_now, "X")  # runs at an absolute time
#   DelayedGreetingJob.perform_async("now")              # runs ASAP (no delay)
#
# While it waits, it lives in Sidekiq's `schedule` set — visible at
# /sidekiq/scheduled. The poller promotes it to the queue when its time arrives.
class DelayedGreetingJob
  include Sidekiq::Job

  sidekiq_options queue: :default, retry: 3

  def perform(name = "world")
    Rails.logger.info "👋 [DelayedGreetingJob] Hello, #{name}! Ran at #{Time.current}"
  end
end

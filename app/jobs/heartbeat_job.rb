# DEMO: a *recurring* job, driven by sidekiq-cron.
#
# You never enqueue this one by hand. It is registered on a cron schedule in
# config/schedule.yml, and sidekiq-cron enqueues it automatically every time the
# schedule fires (see the initializer that loads the schedule).
#
# Manage / inspect it in the dashboard at /sidekiq/cron.
class HeartbeatJob
  include Sidekiq::Job

  sidekiq_options queue: :default, retry: 0

  def perform
    Rails.logger.info "💓 [HeartbeatJob] tick at #{Time.current} — recurring cron job fired"
  end
end

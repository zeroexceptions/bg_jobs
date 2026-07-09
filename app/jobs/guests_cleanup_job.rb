class GuestsCleanupJob
  include Sidekiq::Job

  # Native Sidekiq sets everything through sidekiq_options (there is no
  # `queue_as` — that's ActiveJob). :default is the only queue a worker listens
  # on (see config/sidekiq.yml), so the job actually gets picked up.
  sidekiq_options queue: :default, retry: 3

  def perform
    # Do something later
    Rails.logger.info " [GuestsCleanupJob] cleanup at #{Time.current} — fired via native Sidekiq"
  end
end

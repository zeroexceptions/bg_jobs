redis_url = ENV.fetch("REDIS_URL", "redis://localhost:6379/0")

Sidekiq.configure_server do |config|
  config.redis = { url: redis_url }

  # Load recurring (cron) jobs from config/schedule.yml on server boot.
  # Guarded so the app still boots if sidekiq-cron isn't installed yet.
  config.on(:startup) do
    schedule_file = Rails.root.join("config", "schedule.yml")

    if File.exist?(schedule_file) && defined?(Sidekiq::Cron::Job)
      Sidekiq::Cron::Job.load_from_hash!(YAML.load_file(schedule_file))
    end
  end
end

Sidekiq.configure_client do |config|
  config.redis = { url: redis_url }
end

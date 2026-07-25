Airbrake.configure do |config|
  config.host = ENV.fetch('ERRBIT_HOST', 'http://errbit:3000')
  config.error_host = ENV.fetch('ERRBIT_HOST', 'http://errbit:3000')

  config.project_id = ENV.fetch('ERRBIT_PROJECT_ID', 1)
  # config.project_key = ENV.fetch('ERRBIT_PROJECT_KEY', '75176628e5ff2ab953396df2cd107bef')
  config.project_key = "45f5a664dafc85cf7dac6c05ec012953" # development

  config.environment = Rails.env
  config.ignore_environments = %w(test)

  config.job_stats = false
  config.query_stats = false
  config.performance_stats = false
  config.remote_config = false
  config.error_notifications = true
end
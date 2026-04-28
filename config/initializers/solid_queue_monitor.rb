# config/initializers/solid_queue_monitor.rb
SolidQueueMonitor.setup do |config|
  # Enable or disable authentication
  # By default, authentication is disabled for ease of setup
  config.authentication_enabled = false

  # Set the username for HTTP Basic Authentication (only used if authentication is enabled)
  # Supports static values, ENV variables, or callables (Proc/Lambda)
  config.username = 'admin'

  # Set the password for HTTP Basic Authentication (only used if authentication is enabled)
  # Supports static values, ENV variables, or callables (Proc/Lambda)
  config.password = 'password'

  # Number of jobs to display per page
  config.jobs_per_page = 25

  # Auto-refresh settings
  # Enable or disable auto-refresh globally (users can still toggle it in the UI)
  config.auto_refresh_enabled = true

  # Auto-refresh interval in seconds (default: 30)
  config.auto_refresh_interval = 30

  # Disable the chart on the overview page to skip chart queries entirely
  # config.show_chart = true
end

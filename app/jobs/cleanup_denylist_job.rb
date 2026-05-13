class CleanupDenylistJob < ApplicationJob
  queue_as :default

  def perform
    JwtDenylist.where("exp < ?", Time.current).delete_all
  rescue StandardError => e
    Airbrake.notify(e, job: "CleanupDenylistJob")
  end
end

class CleanupDenylistJob < ApplicationJob
  queue_as :default

  def perform
    JwtDenylist.where("exp < ?", Time.current).delete_all
  end
end

# frozen_string_literal: true

Rails.application.config.to_prepare do
  # Silencia as queries de heartbeat (last_heartbeat_at) para não poluir o console e os logs
  SolidQueue::Process.logger = Logger.new(nil)

  # Dica: Se quiser silenciar TODAS as queries internas do banco do Solid Queue, descomente a linha abaixo:
  # SolidQueue::Record.logger = Logger.new(nil)
end
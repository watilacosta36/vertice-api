# Valida a unicidade de uma chave específica dentro de uma coluna JSONB.

class UniquenessOnJsonbKeyValidator < ActiveModel::EachValidator
  def validate_each(record, attribute, value)
    key = options.fetch(:key)
    message = options.fetch(:message, "já possui este valor registrado")

    return unless value.is_a?(Hash) && value[key].present?

    begin
      scope = record.class.where("#{attribute}->>'#{key}' = ?", value[key])
      scope = scope.where.not(id: record.id) if record.persisted?
      record.errors.add(attribute, message) if scope.exists?
    rescue StandardError => e
      Airbrake.notify(e, component: "UniquenessOnJsonbKeyValidator", record_class: record.class.name)

      record.errors.add(:base, "Não foi possível validar as informações no momento devido a uma instabilidade.")
    end
  end
end
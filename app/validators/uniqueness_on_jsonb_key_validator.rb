# frozen_string_literal: true

# Valida a unicidade de uma chave específica dentro de uma coluna JSONB.
#
# Exemplo de uso no modelo:
#   validates :subscription, uniqueness_on_jsonb_key: { key: 'endpoint' }
#
class UniquenessOnJsonbKeyValidator < ActiveModel::EachValidator
  def validate_each(record, attribute, value)
    key = options.fetch(:key)
    message = options.fetch(:message, "já possui este valor registrado")

    return unless value.is_a?(Hash) && value[key].present?

    scope = record.class.where("#{attribute}->>'#{key}' = ?", value[key])
    scope = scope.where.not(id: record.id) if record.persisted?

    record.errors.add(attribute, message) if scope.exists?
  end
end
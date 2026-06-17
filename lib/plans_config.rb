# frozen_string_literal: true

module PlansConfig
  PLANS = {
    "mensal" => {
      label:           "Mensal",
      description:     "Assinatura mensal — Acervo Imob",
      price_brl:       49.00,
      billing_cycle:   "MONTHLY",
      installments:    1,
      charge_types:    ["DETACHED"],
    },
    "semestral" => {
      label:           "Semestral",
      description:     "Assinatura semestral — Acervo Imob",
      price_brl:       204.00,
      billing_cycle:   "MONTHLY", # cobrado a cada 6 meses
      installments:    6,
      charge_types: %w[DETACHED INSTALLMENT],
    },
    "anual" => {
      label:           "Anual",
      description:     "Assinatura anual — Acervo Imob",
      price_brl:       288.00,
      billing_cycle:   "MONTHLY",
      installments:    12,
      charge_types: %w[DETACHED INSTALLMENT],
    },
  }.freeze

  def self.find!(plan_id)
    PLANS.fetch(plan_id) { raise ArgumentError, "Plano inválido: #{plan_id}" }
  end

  def self.valid?(plan_id)
    PLANS.key?(plan_id)
  end
end

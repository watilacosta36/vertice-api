class Document < ApplicationRecord
  belongs_to :client

  has_one_attached :file

  validates :client_id,
            :document_type,
            :document_type_label, presence: true

  validates :description, length: { maximum: 255 }

  def self.chose_document_type_label(type)
    case type
    when "rg"
      "Cédula de Identidade"
    when "cpf"
      "Cadastro de Pessoa Física"
    when "proof_of_income"
      "Comprovante de Renda"
    when "proof_of_address"
      "Comprovante de Residência"
    when "marriage_certificate"
      "Certidão de Casamento"
    when "work_card"
      "Carteira de Trabalho"
    else
      "Outros Documentos"
    end
  end
end

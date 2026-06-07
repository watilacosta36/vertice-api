class Document < ApplicationRecord
  belongs_to :client

  has_one_attached :file

  validates :client_id,
            :document_type,
            :document_type_label, presence: true

  validates :description, length: { maximum: 255 }
  validates :file, presence: true

  DOCUMENT_TYPES = {
    "rg" => "Cédula de Identidade",
    "cpf" => "Cadastro de Pessoa Física",
    "proof_of_income" => "Comprovante de Renda",
    "proof_of_address" => "Comprovante de Residência",
    "marriage_certificate" => "Certidão de Casamento",
    "work_card" => "Carteira de Trabalho"
  }.freeze

  def self.chose_document_type_label(type)
    DOCUMENT_TYPES.fetch(type, "Outros Documentos")
  end
end

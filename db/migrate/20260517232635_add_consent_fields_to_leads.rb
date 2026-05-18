class AddConsentFieldsToLeads < ActiveRecord::Migration[8.1]
  def change
    add_column :leads, :consented_at, :datetime
    add_column :leads, :consent_version, :string
  end
end

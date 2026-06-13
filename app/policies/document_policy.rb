# frozen_string_literal: true

class DocumentPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def initialize(user, scope)
      @user = user
      @scope = scope
    end

    def resolve = scope.joins(:client).where(clients: { tenant_id: user.id })
  end

  def index? = true

  def create?
    record.client.present? && record.client.tenant_id == user.id
  end

  def signed_url? = create?

  def destroy? = create?

  def zip_download? = create?
end

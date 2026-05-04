# frozen_string_literal: true

class ClientPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def initialize(user, scope)
      @user = user
      @scope = scope
    end

    def resolve
      scope.where(tenant_id: user.id)
    end
  end

  def index?
    user.member? || user.admin?
  end

  def create?
    record.tenant_id == user.id
  end

  def destroy?
    record.tenant_id == user.id
  end

  def update?
    record.tenant_id == user.id
  end

  def status?
    update?
  end
end

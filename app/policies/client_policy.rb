# frozen_string_literal: true

class ClientPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def initialize(user, scope)
      @user = user
      @scope = scope
    end

    def resolve = scope.where(tenant_id: user.id)
  end

  def index? = user.member? || user.admin?

  def create? = user_client?

  def destroy? = user_client?

  def update? = user_client?

  def status? = update?

  def documents? = user_client?

  private

  def user_client? = record.tenant_id == user.id
end

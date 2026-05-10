# frozen_string_literal: true

class NotificationSettingPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def initialize(user, scope)
      @user = user
      @scope = scope
    end

    def resolve
      scope.where(user_id: user.id)
    end
  end

  def index?
    user.member? || user.admin?
  end

  def update?
    user.member? || user.admin?
  end
end

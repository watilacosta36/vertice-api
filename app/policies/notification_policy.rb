# frozen_string_literal: true

class NotificationPolicy < ApplicationPolicy
  # class Scope < ApplicationPolicy::Scope
  #   def initialize(user, scope)
  #     @user = user
  #     @scope = scope
  #   end
  #
  #   def resolve
  #   end
  # end

  def subscribe?
    user.present? && user.member?
  end

  def destroy_all?
    user.present? && user.member?
  end
end

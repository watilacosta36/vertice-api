# frozen_string_literal: true

class UserPolicy < ApplicationPolicy
  def me?
    user.present? && record == user
  end

  def signout? = me?
end

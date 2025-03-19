class SharePolicy < ApplicationPolicy
  # See https://actionpolicy.evilmartians.io/#/writing_policies

  def index?
    only_admin_or_owner
  end

  def create?
    only_admin_or_owner
  end

  private

  def only_admin_or_owner
    shareable = record.shareable
    role = record.role.to_sym

    return shareable.admin?(user) || role == :admin if shareable.is_a?(Project)

    shareable.effective_role_for(user) == :admin || shareable.project.admin?(user)
  end

  # Scoping
  # See https://actionpolicy.evilmartians.io/#/scoping
  #
  # relation_scope do |relation|
  #   next relation if user.admin?
  #   relation.where(user: user)
  # end
end

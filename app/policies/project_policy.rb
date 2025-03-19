# Base class for application policies
class ProjectPolicy < ApplicationPolicy
  def update?
    record.admin?(user) || record.user == user
  end

  def show?
    record.admin?(user) || record.user == user || record.shared_with?(user)
  end

  def destroy?
    record.admin?(user) || record.user == user
  end
end

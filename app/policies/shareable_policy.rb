# Base class for application policies
class ShareablePolicy < ApplicationPolicy
  def update?
    role = record.effective_role_for(user)
    record.project.admin?(user) || record.user == user || Share.roles[role] >= Share.roles[:collaborator]
  end

  def show?
    record.project.admin?(user) || record.user == user || record.shared_with?(user)
  end

  def destroy?
    record.project.admin?(user) || record.user == user || record.effective_role_for(user) == :admin
  end
end

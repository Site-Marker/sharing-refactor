# Base class for application policies
class CommentPolicy < ApplicationPolicy
  def create?
    role = record.commentable.effective_role_for(user)
    record.commentable.project.admin?(user) || record.commentable.user == user || Share.roles[role] >= Share.roles[:reviewer]
  end
end

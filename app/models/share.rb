class Share < ApplicationRecord
  has_paper_trail
  belongs_to :user
  belongs_to :shareable, polymorphic: true

  enum role: {
    reader: 0,
    reviewer: 1,
    collaborator: 2,
    admin: 3
  }, _default: :reader

  validates :user_id, uniqueness: { scope: %i[shareable_id shareable_type] }
  validate :role_lte_parent_role
  validate :no_child_with_higher_role

  private

  def role_lte_parent_role
    return unless shareable.project

    parent_role = shareable.project.effective_role_for(user)
    return unless parent_role

    return if Share.roles[role] <= Share.roles[parent_role]

    errors.add(:role, 'must be less than or equal to parent role')
  end

  def no_child_with_higher_role
    return unless shareable.is_a?(Project)

    user_reports = Report.where(project: shareable).shared_with(user)
    user_documents = Document.where(project: shareable).shared_with(user)

    (user_reports | user_documents).each do |child|
      child_role = child.effective_role_for(user)
      next if Share.roles[role] >= Share.roles[child_role]

      errors.add(:role, "must be greater than or equal to child role #{child_role} in #{child.class} #{child.id}")
      break
    end
  end
end

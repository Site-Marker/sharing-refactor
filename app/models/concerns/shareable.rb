module Shareable
  extend ActiveSupport::Concern

  included do
    has_many :shares,
             as: :shareable,
             dependent: :destroy,
             class_name: 'Share'
    has_many :shared_users,
             through: :shares,
             source: :user

    belongs_to :project, optional: true

    scope :shared_with, ->(user) { joins(:shares).where(shares: { user: user }) }
    scope :with_role, ->(role) { joins(:shares).where(shares: { role: Share.roles[role] }) }
    scope :shared_users_included, -> { includes(shares: :user) }
  end

  def shared_with?(user)
    effective_role_for(user).present?
  end

  def effective_role_for(user)
    direct_share = shares.find_by(user: user)

    if direct_share
      direct_share.role.to_sym
    elsif project
      project.effective_role_for(user)
    end
  end
end

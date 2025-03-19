class Project < ApplicationRecord
  include Shareable

  belongs_to :user

  has_many :documents, dependent: :destroy
  has_many :reports, dependent: :destroy

  validates :name, presence: true
  validates :description, presence: true

  def admin?(user)
    effective_role_for(user) == 'admin' || user == self.user
  end
end

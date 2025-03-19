class Report < ApplicationRecord
  include Shareable

  belongs_to :project
  belongs_to :user

  validates :title, presence: true
end

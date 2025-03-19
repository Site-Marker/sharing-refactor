class Report < ApplicationRecord
  include Shareable
  include Commentable

  belongs_to :project
  belongs_to :user

  validates :title, presence: true
end

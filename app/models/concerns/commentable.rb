module Commentable
  extend ActiveSupport::Concern

  included do
    has_many :comments,
             as: :commentable,
             dependent: :destroy,
             class_name: 'Comment'

    scope :with_comments_included, -> { includes(comments: :user) }
  end
end

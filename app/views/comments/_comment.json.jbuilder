json.extract! comment, :id, :commentable_type, :commentable_id, :body, :created_at, :updated_at
json.user comment.user, partial: 'users/user', as: :user
json.url comment_url(comment, format: :json)

json.extract! report, :id, :title, :project_id, :created_at, :updated_at
json.shared_with report.shares do |share|
  json.partial! 'users/user', user: share.user
  json.permission share.role
end
json.comments report.comments, partial: 'comments/comment', as: :comment
json.url report_url(report, format: :json)

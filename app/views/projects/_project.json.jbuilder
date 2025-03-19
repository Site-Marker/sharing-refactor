json.extract! project, :id, :name, :description, :user_id, :created_at, :updated_at
json.shared_with project.shares do |share|
  json.partial! 'users/user', user: share.user
  json.permission share.role
end
json.url project_url(project, format: :json)

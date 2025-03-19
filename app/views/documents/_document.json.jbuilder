json.extract! document, :id, :name, :project_id, :created_at, :updated_at
json.shared_with document.shares do |share|
  json.partial! 'users/user', user: share.user
  json.permission share.role
end
json.url document_url(document, format: :json)

class ApplicationController < ActionController::Base
  rescue_from ActionPolicy::Unauthorized do
    if request.format.json?
      head :not_found
    else
      redirect_to root_path, alert: 'Access denied.'
    end
  end
end

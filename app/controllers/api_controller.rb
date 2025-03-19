class ApiController < ApplicationController
  before_action :render_root_unless_json
  before_action :set_paper_trail_whodunnit
  rescue_from ActionController::ParameterMissing do |e|
    render json: { error: e.message }, status: :unprocessable_entity
  end

  private

  def render_root_unless_json
    render 'home/index' unless request.format.json?
  end
end

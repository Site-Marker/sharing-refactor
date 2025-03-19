class ProjectsController < ApiController
  before_action :authenticate_user!
  before_action :set_project, only: %i[show edit update destroy]

  # GET /projects or /projects.json
  def index
    shared_projects_ids = Share.where(user: current_user, shareable_type: 'Project').map(&:shareable_id)
    @projects = current_user.created_projects.shared_users_included.all
    @projects |= Project.where(id: shared_projects_ids).shared_users_included.all
  end

  # GET /projects/1 or /projects/1.json
  def show
    @project = Project.where(id: params[:id]).shared_users_included.first
    authorize! @project
  end

  # GET /projects/new
  def new
    @project = Project.new
  end

  # GET /projects/1/edit
  def edit
    @project = Project.where(id: params[:id]).shared_users_included.first
  end

  # POST /projects or /projects.json
  def create
    @project = current_user.created_projects.build(project_params)

    respond_to do |format|
      if @project.save
        format.html { redirect_to @project, notice: 'Project was successfully created.' }
        format.json { render :show, status: :created, location: @project }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @project.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /projects/1 or /projects/1.json
  def update
    authorize! @project
    respond_to do |format|
      if @project.update(project_params)
        format.html { redirect_to @project, notice: 'Project was successfully updated.' }
        format.json { render :show, status: :ok, location: @project }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @project.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /projects/1 or /projects/1.json
  def destroy
    authorize! @project
    @project.destroy!

    respond_to do |format|
      format.html { redirect_to projects_path, status: :see_other, notice: 'Project was successfully destroyed.' }
      format.json { head :no_content }
    end
  end

  private

  # Use callbacks to share common setup or constraints between actions.
  def set_project
    share = Share.where(user: current_user, shareable_type: 'Project', shareable_id: params[:id]).first
    @project = current_user.created_projects.find_by(id: params[:id]) || share&.shareable

    raise ActiveRecord::RecordNotFound unless @project
  end

  # Only allow a list of trusted parameters through.
  def project_params
    params.require(:project).permit(:name, :description)
  end
end

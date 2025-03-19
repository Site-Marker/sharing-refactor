class DocumentsController < ApiController
  before_action :authenticate_user!
  before_action :set_project, only: %i[index create]
  before_action :set_document, only: %i[show edit update destroy]

  # GET /documents or /documents.json
  def index
    shared_documents_ids = Share.where(user: current_user, shareable_type: 'Report').map(&:shareable_id)
    @documents = @project ? @project.documents.shared_users_included : current_user.created_documents.shared_users_included.all
    @documents |= Document.where(id: shared_documents_ids).shared_users_included.all
  end

  # GET /documents/1 or /documents/1.json
  def show
    @document = Document.where(id: params[:id]).shared_users_included.first
    authorize! @document
  end

  # GET /documents/new
  def new
    @document = Document.new
  end

  # GET /documents/1/edit
  def edit; end

  # POST /documents or /documents.json
  def create
    @document = @project ? @project.documents.build(document_params) : current_user.created_documents.build(document_params)
    @document.user = current_user if @project

    respond_to do |format|
      if @document.save
        format.html { redirect_to @document, notice: 'Document was successfully created.' }
        format.json { render :show, status: :created, location: @document }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @document.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /documents/1 or /documents/1.json
  def update
    authorize! @document
    respond_to do |format|
      if @document.update(document_params)
        format.html { redirect_to @document, notice: 'Document was successfully updated.' }
        format.json { render :show, status: :ok, location: @document }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @document.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /documents/1 or /documents/1.json
  def destroy
    authorize! @document
    @document.destroy!

    respond_to do |format|
      format.html { redirect_to documents_path, status: :see_other, notice: 'Document was successfully destroyed.' }
      format.json { head :no_content }
    end
  end

  private

  def set_project
    share = Share.where(user: current_user, shareable_type: 'Project', shareable_id: params[:id]).first
    @project = current_user.created_projects.find_by(id: params[:project_id]) if params[:project_id]
    @project ||= share&.shareable
  end

  # Use callbacks to share common setup or constraints between actions.
  def set_document
    share = Share.where(user: current_user, shareable_type: 'Document', shareable_id: params[:id]).first
    @document = current_user.created_documents.find_by(id: params[:id]) || share&.shareable
  end

  # Only allow a list of trusted parameters through.
  def document_params
    params.require(:document).permit(:name, :project_id)
  end
end

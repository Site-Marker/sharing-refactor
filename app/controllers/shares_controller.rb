class SharesController < ApiController
  protect_from_forgery with: :null_session
  before_action :authenticate_user!

  # GET /shares/:id or /shares/:id.json
  def show
    @share = Share.find(params[:id])
    authorize! @share

    respond_to do |format|
      format.json
    end
  end

  # POST /shares or /shares.json
  def create
    @share = Share.where(shareable_id: share_params[:shareable_id], shareable_type: share_params[:shareable_type],
                         user_id: share_params[:user_id]).first_or_initialize
    @share.role = share_params[:role]
    authorize! @share

    respond_to do |format|
      if @share.save
        format.html { redirect_to @share.shareable, notice: 'Share was successfully created.' }
        format.json { render :show, status: :created, location: @share }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @share.errors, status: :unprocessable_entity }
      end
    end
  end

  private

  # Only allow a list of trusted parameters through.
  def share_params
    params.require(:share).permit(:role, :shareable_id, :shareable_type, :user_id)
  end
end

class ApplicationController < ActionController::Base
  protect_from_forgery with: :null_session

  def current_user
    return @current_user if @current_user

    header = request.headers["Authorization"]
    token = header.split(" ").last if header.present?
    decoded = JwtUtil.decode(token) if token

    @current_user = User.find_by(id: decoded[:user_id]) if decoded
  end

  private

  def authenticate_user!
    unless current_user
      render json: { status: "error", message: "Unauthorized" }, status: :unauthorized
    end
  end
end

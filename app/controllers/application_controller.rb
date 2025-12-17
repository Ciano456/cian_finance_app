# ============================================
# Student Name: Cian O'Connor
# Student Email: x22109668@student.ncirl.ie
# Student Number: 22109668
# ============================================

class ApplicationController < ActionController::Base
  allow_browser versions: :modern
  stale_when_importmap_changes

  protect_from_forgery with: :exception

  helper_method :current_user, :logged_in?

  before_action :require_login!

  private

  # Sessions are cookie-only; no user model here, just a simple hash
  def current_user
    @current_user ||= session[:user]
  end

  def logged_in?
    current_user.present?
  end

  def require_login!
    unless logged_in?
      redirect_to login_path, alert: "You must be logged in to access this page."
    end
  end
end

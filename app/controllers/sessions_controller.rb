# ============================================
# Student Name: Cian O'Connor
# Student Email: x22109668@student.ncirl.ie
# Student Number: 22109668
# ============================================

class SessionsController < ApplicationController
  skip_before_action :require_login!, only: [ :new, :create ]
  def new
    if params[:logout] == "true"
      reset_session
      flash.now[:notice] = "You’ve been logged out."
    elsif current_user
      redirect_to picker_path
    end
  end


  def create
    # Prototype auth: users are configured via ENV so no credentials are hardcoded in GitHub.
    users = {
      ENV["ADMIN_USER"]   => { hash: ENV["ADMIN_HASH"],   role: ENV["ADMIN_ROLE"]   },
      ENV["FIN_USER"]     => { hash: ENV["FIN_HASH"],     role: ENV["FIN_ROLE"]     },
      ENV["ACCOUNT_USER"] => { hash: ENV["ACCOUNT_HASH"], role: ENV["ACCOUNT_ROLE"] }
    }.compact # remove nil keys if a user isn't configured

    username = params[:username].to_s.strip
    password = params[:password].to_s

    user = users[username]

    if user.nil? || user[:hash].to_s.strip.empty?
      flash.now[:alert] = "Invalid username or password."
      return render :new, status: :unprocessable_entity
    end

    if BCrypt::Password.new(user[:hash]) == password
      session[:user] = { "username" => username, "role" => user[:role].to_s }
      flash[:notice] = "Welcome back, #{username}!"
      redirect_to picker_path
    else
      flash.now[:alert] = "Invalid username or password."
      render :new, status: :unprocessable_entity
    end
  rescue BCrypt::Errors::InvalidHash
    flash.now[:alert] = "Login configuration error. Stored hash is invalid."
    render :new, status: :unprocessable_entity
  end



  def destroy
    reset_session
    redirect_to login_path(logout: true)
  end
end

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
    # Quick auth stub for the prototype; swap for real user table later
    users = {
      "admin" => {
        hash: "$2a$12$CohmB81CGxbkN.Vmu6ALOetO1umU36xGQ/vn0ewRNyK/ojCJGArVy",
        role: "admin"
      }
    }

    username = params[:username].to_s.strip
    password = params[:password].to_s
    user = users[username]

    if user.nil? || user[:hash].to_s.empty?
      flash.now[:alert] = "Credentials not configured. Check ADMIN_USER/ADMIN_HASH in .env"
      return render :new, status: :unprocessable_entity
    end

    if BCrypt::Password.new(user[:hash]) == password
      session[:user] = { "username" => username, "role" => user[:role] }
      flash[:notice] = "Welcome back, #{username}!"
      redirect_to picker_path
    else
      flash.now[:alert] = "Invalid username or password."
      render :new, status: :unprocessable_entity
    end
  rescue BCrypt::Errors::InvalidHash
    flash.now[:alert] = "Stored hash is invalid. Regenerate with BCrypt::Password.create(...) and update .env"
    render :new, status: :unprocessable_entity
  end


  def destroy
    reset_session
    redirect_to login_path(logout: true)
  end
end

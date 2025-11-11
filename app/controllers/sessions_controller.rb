class SessionsController < ApplicationController
  def new
    redirect_to picker_path if current_user
  end

  def create
  # TEMPORARY: hardcode admin so you can proceed
users = {
  'admin' => {
    hash: '$2a$12$DpHXccaK9Zup3nG6DEqNhezZUu17vVHETLDI8evITG2gICZ215qgm',
    role: 'admin'
  }
}

  username = params[:username]
  password = params[:password]
  user = users[username]

  if user.nil? || user[:hash].to_s.empty?
    flash.now[:alert] = 'Credentials not configured. Check ADMIN_USER/ADMIN_HASH in .env'
    return render :new, status: :unprocessable_entity
  end

  begin
    if BCrypt::Password.new(user[:hash]) == password
      session[:user] = { 'username' => username, 'role' => user[:role] }
      redirect_to picker_path(month_num: Time.zone.now.month)
    else
      flash.now[:alert] = 'Invalid username or password.'
      render :new, status: :unprocessable_entity
    end
  rescue BCrypt::Errors::InvalidHash
    flash.now[:alert] = 'Stored hash is invalid. Regenerate with BCrypt::Password.create(...) and update .env'
    render :new, status: :unprocessable_entity
  end
end


  def destroy
    reset_session
    redirect_to login_path
  end
end

class UnlocksController < ApplicationController
  limit_password_attempts only: :create

  def create
    if correct_password?
      unlock_device
      redirect_to root_path, status: :see_other
    else
      show_password_error "Wrong password"
    end
  end
end

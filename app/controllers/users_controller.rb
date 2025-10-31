class UsersController < ApplicationController
  def ping
    render json: { status: "ok", time: Time.now.utc }, status: :ok
  end
end

class RedisDemoController < ApplicationController
  skip_before_action :verify_authenticity_token

  def ping
    return render json: { error: "REDIS_URL is not set" }, status: :service_unavailable if REDIS.nil?

    render json: { ok: true, pong: REDIS.ping }
  rescue Redis::BaseError => e
    render json: { ok: false, error: e.message }, status: :bad_gateway
  end
end

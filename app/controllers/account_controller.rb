require "net/http"
require "json"

class AccountController < ApplicationController
  skip_before_action :verify_authenticity_token

  def create_account
    email = params[:email].to_s.strip.downcase
    password = params[:password].to_s

    if email.blank? || password.blank?
      return render json: { error: "email and password are required" }, status: :unprocessable_entity
    end

    uri = URI("#{ENV['SUPABASE_URL']}/auth/v1/signup")
    req = Net::HTTP::Post.new(uri)
    req["apikey"] = ENV["SUPABASE_ANON_KEY"]
    req["Content-Type"] = "application/json"
    req.body = { email: email, password: password }.to_json

    res  = Net::HTTP.start(uri.host, uri.port, use_ssl: true) { |http| http.request(req) }
    body = JSON.parse(res.body) rescue {}

    unless res.is_a?(Net::HTTPSuccess)
      return render json: { error: body["msg"] || "signup failed" }, status: :unprocessable_entity
    end

    user_id = body.dig("user", "id") || body["id"]

    token = ApiKeyGenerator.account_token
    Account.create!(
      id: user_id,
      email: email,
      api_key_hash: ApiKeyGenerator.hash(token),
      api_key_prefix: ApiKeyGenerator.prefix(token)
    )

    render json: {
      id: user_id,
      email: email,
      api_key: token,
      api_key_prefix: ApiKeyGenerator.prefix(token)
    }, status: :created
  rescue ActiveRecord::RecordNotUnique
    render json: { error: "account already exists" }, status: :conflict
  end

  def login
    email = params[:email].to_s.strip.downcase
    password = params[:password].to_s

    if email.blank? || password.blank?
      return render json: { error: "email and password are required" }, status: :unprocessable_entity
    end

    uri = URI("#{ENV['SUPABASE_URL']}/auth/v1/token?grant_type=password")
    req = Net::HTTP::Post.new(uri)
    req["apikey"] = ENV["SUPABASE_ANON_KEY"]
    req["Content-Type"] = "application/json"
    req.body = { email: email, password: password }.to_json

    res  = Net::HTTP.start(uri.host, uri.port, use_ssl: true) { |http| http.request(req) }
    body = JSON.parse(res.body) rescue {}

    unless res.is_a?(Net::HTTPSuccess)
      return render json: { error: body["error_description"] || body["msg"] || "login failed" }, status: :unauthorized
    end

    render json: {
      access_token: body["access_token"],
      refresh_token: body["refresh_token"],
      user: { id: body.dig("user", "id"), email: body.dig("user", "email") }
    }, status: :ok
  end

  def refresh
    refresh_token = params[:refresh_token].to_s

    if refresh_token.blank?
      return render json: { error: "refresh_token is required" }, status: :unprocessable_entity
    end

    uri = URI("#{ENV['SUPABASE_URL']}/auth/v1/token?grant_type=refresh_token")
    req = Net::HTTP::Post.new(uri)
    req["apikey"] = ENV["SUPABASE_ANON_KEY"]
    req["Content-Type"] = "application/json"
    req.body = { refresh_token: refresh_token }.to_json

    res  = Net::HTTP.start(uri.host, uri.port, use_ssl: true) { |http| http.request(req) }
    body = JSON.parse(res.body) rescue {}

    unless res.is_a?(Net::HTTPSuccess)
      return render json: { error: body["error_description"] || body["msg"] || "refresh failed" }, status: :unauthorized
    end

    render json: {
      access_token: body["access_token"],
      refresh_token: body["refresh_token"]
    }, status: :ok
  end
end

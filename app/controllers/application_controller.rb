require "net/http"
require "json"
require "digest"

class ApplicationController < ActionController::Base
  private

  def current_account_id
    return @current_account_id if defined?(@current_account_id)

    token = request.authorization.to_s.delete_prefix("Bearer ")
    return nil if token.blank?

    if token.start_with?("agnt_acct_")
      account = Account.find_by(api_key_hash: Digest::SHA256.hexdigest(token))
      @current_account_id = account&.id
    else
      @current_account_id = supabase_user_id(token)
    end
  end

  def supabase_user_id(token)
    uri = URI("#{ENV['SUPABASE_URL']}/auth/v1/user")
    req = Net::HTTP::Get.new(uri)
    req["apikey"] = ENV["SUPABASE_ANON_KEY"]
    req["Authorization"] = "Bearer #{token}"

    res = Net::HTTP.start(uri.host, uri.port, use_ssl: true) { |http| http.request(req) }
    return nil unless res.is_a?(Net::HTTPSuccess)

    JSON.parse(res.body)["id"]
  rescue StandardError
    nil
  end

  def current_project
    return @current_project if defined?(@current_project)

    token = request.authorization.to_s.delete_prefix("Bearer ")
    @current_project = token.present? ? Project.find_by(token_hash: Digest::SHA256.hexdigest(token)) : nil
  end
end

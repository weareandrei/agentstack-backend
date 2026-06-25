class ApiKeysController < ApplicationController
  skip_before_action :verify_authenticity_token

  def show
    account = current_account
    return head :unauthorized unless account

    render json: api_key_json(account)
  end

  def rotate
    account = current_account
    return head :unauthorized unless account

    token = ApiKeyGenerator.account_token
    account.update!(
      api_key_hash: ApiKeyGenerator.hash(token),
      api_key_prefix: ApiKeyGenerator.prefix(token)
    )

    render json: api_key_json(account).merge(token: token)
  end

  private

  def current_account
    account_id = current_account_id
    return nil unless account_id

    Account.find_by(id: account_id)
  end

  def api_key_json(account)
    {
      api_key_prefix: account.api_key_prefix,
      has_key: account.api_key_hash.present?
    }
  end
end

module Logs
  class JwtController < BaseController
    def index
      account_id = current_account_id
      return head :unauthorized unless account_id

      project = Project.find_by(id: params[:project_id], account_id: account_id)
      return head :not_found unless project

      logs = fetch_logs(
        project,
        limit: dashboard_read_limit,
        offset: page_offset,
        from: params[:from],
        to: params[:to]
      )
      render json: logs.map(&:as_api_json)
    end

    private

    def dashboard_read_limit
      limit = params[:limit].to_i
      return DASHBOARD_DEFAULT_READ_LIMIT if limit <= 0

      [ limit, MAX_READ_LIMIT ].min
    end
  end
end

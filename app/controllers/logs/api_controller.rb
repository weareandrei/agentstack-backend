module Logs
  class ApiController < BaseController
    skip_before_action :verify_authenticity_token

    def create
      project = current_project
      return head :unauthorized unless project

      payload = parse_body
      return render json: { error: "invalid JSON body" }, status: :bad_request if payload.nil?

      if (error = validate_entry(payload))
        return render json: { error: error }, status: :unprocessable_entity
      end

      entries = [ payload ]

      if LogIngestQueue.available?
        begin
          LogIngestQueue.push(project_id: project.id, entries: entries)
          ProcessLogIngestJob.perform_later
        rescue Redis::BaseError
          insert_logs(project, entries)
        end
      else
        insert_logs(project, entries)
      end

      render json: { received: entries.size }, status: :accepted
    end

    def index
      project = current_project
      return head :unauthorized unless project

      limit = read_page_limit
      offset = page_offset
      logs = fetch_logs(
        project,
        limit: limit,
        offset: offset,
        from: params[:from],
        to: params[:to]
      )

      render json: {
        logs: logs.map(&:as_api_json),
        limit: limit,
        offset: offset
      }
    end
  end
end

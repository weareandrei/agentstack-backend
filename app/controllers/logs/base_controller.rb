module Logs
  class BaseController < ApplicationController
    DEFAULT_READ_LIMIT = 15
    MAX_READ_LIMIT = 100
    DASHBOARD_DEFAULT_READ_LIMIT = 100

    private

    def fetch_logs(project, limit:, offset: 0, from: nil, to: nil)
      scope = project.logs.order(logged_at: :desc, id: :desc)
      scope = scope.where("logged_at >= ?", parsed_time_param(from)) if parsed_time_param(from)
      scope = scope.where("logged_at <= ?", parsed_time_param(to)) if parsed_time_param(to)
      scope.limit(limit).offset(offset)
    end

    def insert_logs(project, entries)
      LogIngestWriter.insert(project: project, entries: entries)
    end

    def validate_entry(entry)
      return "request body must be a JSON object" unless entry.is_a?(Hash)
      return "message is required" if entry["message"].blank?

      nil
    end

    def read_page_limit
      limit = params[:limit].to_i
      return DEFAULT_READ_LIMIT if limit <= 0

      [ limit, MAX_READ_LIMIT ].min
    end

    def page_offset
      [ params[:offset].to_i, 0 ].max
    end

    def parsed_time_param(value)
      return nil if value.blank?

      Time.zone.parse(value.to_s)
    rescue ArgumentError, TypeError
      nil
    end

    def parse_body
      JSON.parse(request.raw_post)
    rescue JSON::ParserError
      nil
    end
  end
end

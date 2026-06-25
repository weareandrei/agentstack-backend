class LogIngestQueue
  QUEUE_KEY = "ingest:queue"

  class << self
    def available?
      REDIS.present?
    end

    def push(project_id:, entries:)
      payload = {
        project_id: project_id,
        entries: entries,
        queued_at: Time.current.iso8601
      }

      REDIS.rpush(QUEUE_KEY, payload.to_json)
    end

    def pop
      raw = REDIS.lpop(QUEUE_KEY)
      return nil if raw.blank?

      JSON.parse(raw)
    end

    def pending?
      REDIS.llen(QUEUE_KEY).to_i.positive?
    end
  end
end

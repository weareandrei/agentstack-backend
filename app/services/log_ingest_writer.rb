class LogIngestWriter
  def self.insert(project:, entries:)
    new(project: project, entries: entries).insert
  end

  def initialize(project:, entries:)
    @project = project
    @entries = entries
  end

  def insert
    now = Time.current
    rows = @entries.map { |entry| log_row(entry, now) }
    Log.insert_all(rows)
    touch_token(now)
    rows.size
  end

  private

  def log_row(entry, now)
    {
      project_id: @project.id,
      level: entry["level"].presence || "info",
      message: entry["message"],
      metadata: entry["metadata"].is_a?(Hash) ? entry["metadata"] : {},
      logged_at: entry["logged_at"].presence || now,
      received_at: now
    }
  end

  def touch_token(now)
    return if @project.token_last_used_at && @project.token_last_used_at > 1.minute.ago

    @project.update_column(:token_last_used_at, now)
  end
end

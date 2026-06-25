class Log < ApplicationRecord
  belongs_to :project

  def as_api_json
    {
      id: id,
      level: level,
      message: message,
      metadata: metadata,
      logged_at: logged_at,
      received_at: received_at
    }
  end
end

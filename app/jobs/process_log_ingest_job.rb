class ProcessLogIngestJob < ApplicationJob
  queue_as :default

  def perform
    loop do
      item = LogIngestQueue.pop
      break unless item

      project = Project.find_by(id: item["project_id"])
      next unless project

      LogIngestWriter.insert(project: project, entries: item["entries"])
    end
  ensure
    ProcessLogIngestJob.perform_later if LogIngestQueue.available? && LogIngestQueue.pending?
  end
end

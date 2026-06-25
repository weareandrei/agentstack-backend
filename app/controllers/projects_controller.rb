class ProjectsController < ApplicationController
  skip_before_action :verify_authenticity_token

  def index
    account_id = current_account_id
    return head :unauthorized unless account_id

    projects = Project.where(account_id: account_id).order(created_at: :desc)
    render json: projects.map { |project| project_json(project).merge(latest_log_at: latest_log_at(project)) }
  end

  def create
    account_id = current_account_id
    return head :unauthorized unless account_id

    name = params[:name].to_s.strip
    return render json: { error: "name is required" }, status: :unprocessable_entity if name.blank?

    token = ApiKeyGenerator.project_token
    project = Project.create!(
      account_id: account_id,
      name: name,
      token_hash: ApiKeyGenerator.hash(token),
      token_prefix: ApiKeyGenerator.prefix(token)
    )

    render json: project_json(project).merge(token: token), status: :created
  end

  def rotate_token
    account_id = current_account_id
    return head :unauthorized unless account_id

    project = Project.find_by(id: params[:project_id], account_id: account_id)
    return head :not_found unless project

    token = ApiKeyGenerator.project_token
    project.update!(
      token_hash: ApiKeyGenerator.hash(token),
      token_prefix: ApiKeyGenerator.prefix(token)
    )

    render json: project_json(project).merge(token: token)
  end

  def update
    account_id = current_account_id
    return head :unauthorized unless account_id

    project = Project.find_by(id: params[:project_id], account_id: account_id)
    return head :not_found unless project

    name = params[:name].to_s.strip
    return render json: { error: "name is required" }, status: :unprocessable_entity if name.blank?

    project.update!(name: name)
    render json: project_json(project)
  end

  def destroy
    account_id = current_account_id
    return head :unauthorized unless account_id

    project = Project.find_by(id: params[:project_id], account_id: account_id)
    return head :not_found unless project

    project.destroy!
    head :no_content
  end

  private

  def project_json(project)
    {
      id: project.id,
      name: project.name,
      token_prefix: project.token_prefix,
      created_at: project.created_at
    }
  end

  def latest_log_at(project)
    project.logs.maximum(:logged_at)
  end
end

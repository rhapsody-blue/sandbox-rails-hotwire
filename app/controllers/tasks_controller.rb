class TasksController < ApplicationController
  before_action :set_task, only: %i[show edit update destroy]

  # Unknown, malformed, or already deleted task IDs all render "Task not found."
  rescue_from ActiveRecord::RecordNotFound, with: :task_not_found

  def index
    @tasks = Task.newest_first
  end

  def show
  end

  def new
    @task = Task.new
  end

  def edit
  end

  def create
    @task = Task.new(task_params)

    if @task.save
      redirect_to @task
    else
      render :new, status: :unprocessable_content
    end
  end

  def update
    if @task.update(task_params)
      redirect_to @task
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @task.destroy!
    redirect_to root_path, status: :see_other
  end

  private
    def set_task
      @task = Task.find(params.expect(:id))
    end

    def task_params
      params.expect(task: %i[title description status])
    end

    def task_not_found
      render :not_found, status: :not_found
    end
end

class TasksController < ApplicationController
  before_action :set_task, only: %i[show edit update destroy]

  # Unknown, malformed, or already deleted task IDs all render "Task not found."
  rescue_from ActiveRecord::RecordNotFound, with: :task_not_found

  def index
    @tasks = visible_tasks.newest_first
  end

  def show
  end

  def new
    @task = Current.user.tasks.build
  end

  def edit
  end

  def create
    @task = Current.user.tasks.build(task_params)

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
    # Tasks outside the user's scope raise RecordNotFound like missing ones,
    # so other users' task IDs are not disclosed.
    def set_task
      @task = visible_tasks.find(params.expect(:id))
    end

    def visible_tasks
      Task.visible_to(Current.user)
    end

    def task_params
      params.expect(task: %i[title description status])
    end

    def task_not_found
      render :not_found, status: :not_found
    end
end

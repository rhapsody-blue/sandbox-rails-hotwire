require "rails_helper"

RSpec.describe "Tasks" do
  let(:user) { create(:user) }

  before { sign_in user }

  describe "GET /" do
    it "lists tasks newest first" do
      create(:task, owner: user, title: "Older", created_at: 2.days.ago)
      create(:task, owner: user, title: "Newer", created_at: 1.day.ago)

      get root_path

      expect(response).to have_http_status(:ok)
      expect(response.body.index("Newer")).to be < response.body.index("Older")
    end

    it "shows the empty state" do
      get root_path

      expect(response.body).to include("No tasks yet")
    end
  end

  describe "GET /tasks/:id" do
    it "shows the task" do
      task = create(:task, owner: user, title: "Visible task", status: :done)

      get task_path(task)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Visible task", "Done")
    end

    it "renders Task not found for a missing task" do
      get task_path(SecureRandom.uuid)

      expect(response).to have_http_status(:not_found)
      expect(response.body).to include("Task not found.")
    end

    it "renders Task not found for a malformed ID" do
      get task_path("not-a-uuid")

      expect(response).to have_http_status(:not_found)
      expect(response.body).to include("Task not found.")
    end
  end

  describe "POST /tasks" do
    it "creates a to-do task and redirects to it" do
      expect {
        post tasks_path, params: { task: { title: "  New task  ", description: "Details" } }
      }.to change(Task, :count).by(1)

      task = Task.last
      expect(task).to have_attributes(title: "New task", description: "Details", status: "todo")
      expect(response).to redirect_to(task_path(task))
    end

    it "re-renders the form with 422 when invalid" do
      expect {
        post tasks_path, params: { task: { title: " " } }
      }.not_to change(Task, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Title is required")
    end

    it "rejects a request without task params" do
      post tasks_path, params: {}

      expect(response).to have_http_status(:bad_request)
    end
  end

  describe "PATCH /tasks/:id" do
    let(:task) { create(:task, owner: user, title: "Before") }

    it "updates the title and status" do
      patch task_path(task), params: { task: { title: "After", status: "in_progress" } }

      expect(response).to redirect_to(task_path(task))
      expect(task.reload).to have_attributes(title: "After", status: "in_progress")
    end

    it "ignores attributes that are not permitted" do
      patch task_path(task), params: { task: { title: "After", priority: "high" } }

      expect(task.reload.priority).to eq("medium")
    end

    it "re-renders the form with 422 for an invalid status" do
      patch task_path(task), params: { task: { title: "After", status: "ARCHIVED" } }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Status is not a valid status")
      expect(task.reload.title).to eq("Before")
    end

    it "renders Task not found when the task was deleted" do
      task.destroy!

      patch task_path(task), params: { task: { title: "Too late" } }

      expect(response).to have_http_status(:not_found)
      expect(response.body).to include("Task not found.")
    end
  end

  describe "DELETE /tasks/:id" do
    it "deletes the task and redirects to the list with 303" do
      task = create(:task, owner: user)

      expect { delete task_path(task) }.to change(Task, :count).by(-1)
      expect(response).to redirect_to(root_path)
      expect(response).to have_http_status(:see_other)
    end

    it "renders Task not found when the task was already deleted" do
      delete task_path(SecureRandom.uuid)

      expect(response).to have_http_status(:not_found)
      expect(response.body).to include("Task not found.")
    end
  end
end

require "rails_helper"

RSpec.describe "Task authorization" do
  let(:alice) { create(:user) }
  let(:bob) { create(:user) }
  let!(:alices_task) { create(:task, owner: alice, title: "Alice's task") }
  let!(:bobs_task) { create(:task, owner: bob, title: "Bob's task") }

  context "as a regular user" do
    before { sign_in alice }

    it "lists only the user's own tasks" do
      get root_path

      expect(response.body).to include("Alice&#39;s task")
      expect(response.body).not_to include("Bob&#39;s task")
    end

    it "treats another user's task like a missing one" do
      get task_path(bobs_task)
      expect(response).to have_http_status(:not_found)

      get edit_task_path(bobs_task)
      expect(response).to have_http_status(:not_found)

      patch task_path(bobs_task), params: { task: { title: "Hijacked" } }
      expect(response).to have_http_status(:not_found)

      delete task_path(bobs_task)
      expect(response).to have_http_status(:not_found)

      expect(bobs_task.reload.title).to eq("Bob's task")
    end

    it "creates tasks owned by the current user, ignoring owner_id" do
      post tasks_path, params: { task: { title: "Mine", owner_id: bob.id } }

      expect(Task.find_by!(title: "Mine").owner).to eq(alice)
    end
  end

  context "as an admin" do
    before { sign_in create(:user, :admin) }

    it "lists every task" do
      get root_path

      expect(response.body).to include("Alice&#39;s task", "Bob&#39;s task")
    end

    it "updates and deletes other users' tasks" do
      patch task_path(bobs_task), params: { task: { title: "Edited by admin" } }
      expect(bobs_task.reload.title).to eq("Edited by admin")

      expect { delete task_path(alices_task) }.to change(Task, :count).by(-1)
    end
  end

  it "applies a role change on the next request" do
    sign_in alice
    alice.update!(role: :admin)

    get root_path

    expect(response.body).to include("Bob&#39;s task")
  end
end

require "rails_helper"

RSpec.describe "Error handling" do
  let(:user) { create(:user) }

  before { sign_in user }

  it "shows the global 404 page for an unknown route" do
    visit "/no-such-page"

    expect(page).to have_css("h1", text: "Page not found")
    click_on "Return to tasks"
    expect(page).to have_current_path(root_path)
  end

  {
    "a missing task" => -> { SecureRandom.uuid },
    "a malformed ID" => -> { "not-a-uuid" }
  }.each do |label, id|
    it "shows Task not found. for #{label}" do
      visit task_path(id.call)

      expect(page).to have_text("Task not found.")
      expect(page).to have_link("Back to tasks")
    end
  end

  it "shows an error when deleting a task that was already removed" do
    task = create(:task, owner: user, title: "Ghost task")
    visit task_path(task)
    task.destroy!

    click_on "Delete Ghost task"
    find("#confirm-dialog[open]").click_on "Delete task"

    expect(page).to have_text("Task not found.")
  end

  it "shows an error when saving a task that was already removed" do
    task = create(:task, owner: user)
    visit edit_task_path(task)
    task.destroy!

    fill_in "Task name", with: "Too late"
    click_on "Save changes"

    expect(page).to have_text("Task not found.")
  end
end

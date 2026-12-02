require "rails_helper"

RSpec.describe "Edit task" do
  let(:user) { create(:user) }

  before { sign_in user }

  let!(:task) { create(:task, owner: user, title: "Original title", status: :todo) }

  it "updates the title and status of a task" do
    visit task_path(task)
    click_on "Edit task"

    fill_in "Task name", with: "Updated title"
    select "In progress", from: "Status"
    click_on "Save changes"

    expect(page).to have_current_path(task_path(task))
    expect(page).to have_css("h1", text: "Updated title")
    expect(page).to have_text("In progress")
  end

  it "shows the server validation error for a blank title" do
    visit edit_task_path(task)

    fill_in "Task name", with: "   "
    click_on "Save changes"

    expect(page).to have_text("Title is required")
    expect(task.reload.title).to eq("Original title")
  end

  it "cancel returns to the detail page without saving" do
    visit edit_task_path(task)

    fill_in "Task name", with: "Discarded"
    click_on "Cancel"

    expect(page).to have_current_path(task_path(task))
    expect(page).to have_css("h1", text: "Original title")
  end
end

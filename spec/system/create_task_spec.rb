require "rails_helper"

RSpec.describe "Create task" do
  let(:user) { create(:user) }

  before { sign_in user }

  it "creates a task and shows it on the detail page and in the list" do
    visit new_task_path

    fill_in "Task name", with: "Prepare project proposal"
    fill_in "Description", with: "Outline goals and timeline."
    click_on "Create task"

    expect(page).to have_css("h1", text: "Prepare project proposal")
    expect(page).to have_text("Outline goals and timeline.")
    expect(page).to have_text("To do")

    click_on "Back to tasks"
    expect(page).to have_css("#tasks", text: "Prepare project proposal")
  end

  it "blocks submission while the required title is empty" do
    visit new_task_path

    click_on "Create task"

    expect(page).to have_current_path(new_task_path)
    expect(find_field("Task name")[:validationMessage]).to be_present
    expect(Task.count).to eq(0)
  end

  it "shows the server validation error, then succeeds after fixing it" do
    visit new_task_path

    fill_in "Task name", with: "   "
    click_on "Create task"

    expect(page).to have_text("Title is required")
    expect(find_field("Task name")["aria-invalid"]).to eq("true")

    fill_in "Task name", with: "Fixed title"
    click_on "Create task"

    expect(page).to have_css("h1", text: "Fixed title")
  end

  it "cancel returns to the task list without creating a task" do
    visit new_task_path

    fill_in "Task name", with: "Never saved"
    click_on "Cancel"

    expect(page).to have_current_path(root_path)
    expect(page).to have_text("No tasks yet")
    expect(Task.count).to eq(0)
  end
end

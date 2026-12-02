require "rails_helper"

RSpec.describe "View task" do
  let(:user) { create(:user) }

  before { sign_in user }

  it "shows all task information and actions" do
    task = create(:task, owner: user, title: "Detailed task", description: "Line one\nLine two", status: :done)

    visit task_path(task)

    expect(page).to have_css("h1", text: "Detailed task")
    expect(page).to have_text("Line one\nLine two")
    expect(page).to have_text("Done")
    expect(page).to have_button("Delete Detailed task")
    expect(page).to have_link("Edit task", href: edit_task_path(task))
  end

  it "shows a placeholder when the task has no description" do
    task = create(:task, owner: user, description: nil)

    visit task_path(task)

    expect(page).to have_text("No description has been added.")
  end

  it "goes back to the task list" do
    task = create(:task, owner: user)

    visit task_path(task)
    click_on "Back to tasks"

    expect(page).to have_current_path(root_path)
  end
end

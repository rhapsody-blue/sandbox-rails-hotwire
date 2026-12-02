require "rails_helper"

RSpec.describe "Task list" do
  let(:user) { create(:user) }

  before { sign_in user }

  it "shows the empty state when there are no tasks" do
    visit root_path

    expect(page).to have_css("h2", text: "No tasks yet")
    click_on "Create task"
    expect(page).to have_current_path(new_task_path)
  end

  it "lists tasks newest first with description and status" do
    create(:task, owner: user, title: "Older task", description: "First", status: :done, created_at: 2.days.ago)
    create(:task, owner: user, title: "Newer task", description: "Second", status: :in_progress, created_at: 1.day.ago)

    visit root_path

    rows = all("#tasks tr")
    expect(rows.map { |row| row.find("strong").text }).to eq([ "Newer task", "Older task" ])
    expect(rows.first).to have_text("Second").and have_text("In progress")
    expect(rows.last).to have_text("First").and have_text("Done")
  end

  it "navigates to the create page from the New task button" do
    visit root_path

    click_on "New task"

    expect(page).to have_css("h1", text: "Create a task")
  end

  it "opens the task detail page when a task is clicked" do
    task = create(:task, owner: user, title: "Open me")

    visit root_path
    click_link "Open me"

    expect(page).to have_current_path(task_path(task))
    expect(page).to have_css("h1", text: "Open me")
  end
end

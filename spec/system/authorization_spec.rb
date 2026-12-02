require "rails_helper"

RSpec.describe "Authorization" do
  let(:alice) { create(:user) }
  let(:bob) { create(:user) }

  it "users only see and open their own tasks" do
    bobs_task = create(:task, owner: bob, title: "Bob's task")
    create(:task, owner: alice, title: "Alice's task")

    sign_in alice

    expect(page).to have_css("#tasks", text: "Alice's task")
    expect(page).to have_no_text("Bob's task")

    visit task_path(bobs_task)
    expect(page).to have_text("Task not found.")
    visit edit_task_path(bobs_task)
    expect(page).to have_text("Task not found.")
  end

  it "a newly created task is invisible to other users" do
    sign_in alice
    click_on "New task"
    fill_in "Task name", with: "Alice only"
    click_on "Create task"
    expect(page).to have_css("h1", text: "Alice only")

    click_on "Log out"
    sign_in bob

    expect(page).to have_text("No tasks yet")
  end

  it "admins see and manage every task" do
    create(:task, owner: bob, title: "Bob's task")

    sign_in create(:user, :admin)

    expect(page).to have_text("(admin)")
    click_link "Bob's task"
    click_on "Edit task"
    fill_in "Task name", with: "Checked by admin"
    click_on "Save changes"

    expect(page).to have_css("h1", text: "Checked by admin")
  end
end

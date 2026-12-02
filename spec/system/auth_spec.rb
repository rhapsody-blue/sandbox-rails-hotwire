require "rails_helper"

RSpec.describe "Authentication" do
  let(:user) { create(:user, email_address: "alice@example.com") }

  it "redirects to the login page and returns to the requested page after signing in" do
    visit new_task_path

    expect(page).to have_css("h1", text: "Welcome to Task Manager")
    fill_in "Email address", with: user.email_address
    fill_in "Password", with: "password"
    click_on "Log in"

    expect(page).to have_css("h1", text: "Create a task")
    expect(page).to have_current_path(new_task_path)
  end

  it "shows an error for wrong credentials" do
    visit new_session_path

    fill_in "Email address", with: user.email_address
    fill_in "Password", with: "wrong-password"
    click_on "Log in"

    expect(page).to have_text("Try another email address or password.")
  end

  it "shows the signed-in user in the sidebar and logs out" do
    sign_in user

    expect(page).to have_text("Signed in as alice@example.com")
    click_on "Log out"

    expect(page).to have_current_path(new_session_path)
    visit root_path
    expect(page).to have_current_path(new_session_path)
  end
end

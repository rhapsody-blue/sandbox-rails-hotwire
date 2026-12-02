require "rails_helper"

RSpec.describe "Sessions" do
  let(:user) { create(:user, email_address: "alice@example.com", password: "password") }

  it "redirects signed-out visitors to the login page and back after signing in" do
    get new_task_path
    expect(response).to redirect_to(new_session_path)

    post session_path, params: { email_address: user.email_address, password: "password" }

    expect(response).to redirect_to(new_task_url)
  end

  it "signs in and starts a session" do
    expect {
      post session_path, params: { email_address: "ALICE@example.com", password: "password" }
    }.to change(user.sessions, :count).by(1)

    expect(response).to redirect_to(root_url)
    get root_path
    expect(response.body).to include("Signed in as", "alice@example.com")
  end

  it "rejects a wrong password" do
    post session_path, params: { email_address: user.email_address, password: "wrong-password" }

    expect(response).to redirect_to(new_session_path)
    follow_redirect!
    expect(response.body).to include("Try another email address or password.")
  end

  it "redirects signed-in users away from the login page" do
    sign_in user

    get new_session_path

    expect(response).to redirect_to(root_path)
  end

  it "signs out and ends the session" do
    sign_in user

    expect { delete session_path }.to change(Session, :count).by(-1)
    expect(response).to redirect_to(new_session_path)
    expect(response).to have_http_status(:see_other)

    get root_path
    expect(response).to redirect_to(new_session_path)
  end

  it "rate limits login attempts" do
    10.times { post session_path, params: { email_address: user.email_address, password: "wrong-password" } }

    post session_path, params: { email_address: user.email_address, password: "password" }

    follow_redirect!
    expect(response.body).to include("Too many attempts. Try again later.")
    expect(user.sessions).to be_empty
  end
end

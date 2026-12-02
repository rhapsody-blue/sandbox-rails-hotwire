require "rails_helper"

RSpec.describe "Error pages" do
  it "renders the global 404 page for an unknown route" do
    get "/no-such-page"

    expect(response).to have_http_status(:not_found)
    expect(response.body).to include("Page not found", "Return to tasks")
  end

  it "renders the 500 page with a retry link for an unexpected error" do
    sign_in create(:user)
    allow(Task).to receive(:visible_to).and_raise(ActiveRecord::ConnectionNotEstablished)

    # The test environment re-raises non-rescuable errors; render them like production does.
    allow(Rails.application).to receive(:env_config)
      .and_wrap_original { |original| original.call.merge("action_dispatch.show_exceptions" => :all) }

    get root_path

    expect(response).to have_http_status(:internal_server_error)
    expect(response.body).to include("An unexpected error occurred. Please try again.")
    expect(response.body).to include(%(href="/">Retry</a>))
  end

  it "sends a nonce-based Content Security Policy" do
    get new_session_path

    expect(response.headers["Content-Security-Policy"]).to match(/script-src 'self' 'nonce-[^']+'/)
  end
end

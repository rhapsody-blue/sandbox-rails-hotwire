# Signs in through the real login form/endpoint, so specs exercise the same
# session cookie as users do. Factory users keep their plain `password`.
module AuthenticationHelpers
  module Request
    def sign_in(user)
      post session_path, params: { email_address: user.email_address, password: user.password }
    end
  end

  module System
    def sign_in(user)
      visit new_session_path
      fill_in "Email address", with: user.email_address
      fill_in "Password", with: user.password
      click_on "Log in"
      expect(page).to have_text("Signed in as #{user.email_address}")
    end
  end
end

RSpec.configure do |config|
  config.include AuthenticationHelpers::Request, type: :request
  config.include AuthenticationHelpers::System, type: :system
end

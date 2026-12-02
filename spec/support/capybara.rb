require "capybara/rspec"

# System specs run headless Chromium. In Docker Compose the browser lives in the
# `selenium` service (SELENIUM_REMOTE_URL), so the app server must listen on all
# interfaces and be addressed by this container's IP; otherwise a local Chrome is used.
Capybara.server = :puma, { Silent: true }
Capybara.default_max_wait_time = 5

RSpec.configure do |config|
  config.before(:each, type: :system) do
    if (remote_url = ENV["SELENIUM_REMOTE_URL"].presence)
      Capybara.server_host = "0.0.0.0"
      Capybara.server_port = 3100
      Capybara.app_host = "http://#{Socket.ip_address_list.find(&:ipv4_private?).ip_address}:#{Capybara.server_port}"
      driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1000 ],
                           options: { browser: :remote, url: remote_url }
    else
      driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1000 ]
    end
  end
end
Capybara.enable_aria_label = true

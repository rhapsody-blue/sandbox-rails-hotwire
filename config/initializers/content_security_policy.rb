# Be sure to restart your server when you modify this file.

# Application-wide Content Security Policy.
# See https://guides.rubyonrails.org/security.html#content-security-policy-header
#
# Scripts (the import map and its modules) and Turbo's progress bar <style> are
# allowed by nonce; everything else is served from the app itself.
Rails.application.configure do
  config.content_security_policy do |policy|
    policy.default_src :self
    policy.base_uri    :self
    policy.font_src    :self, :data
    policy.img_src     :self, :data
    policy.object_src  :none
    policy.script_src  :self
    policy.style_src   :self
    policy.connect_src :self
    policy.frame_ancestors :none
    policy.form_action :self
  end

  # Turbo Drive keeps the <head> of the first page, so the nonce must stay the
  # same across navigations: derive it from the session as the Rails guide suggests.
  # A first-time visitor has no session ID yet (the nonce would be empty and
  # every script blocked), so write to the session to make Rack create one.
  config.content_security_policy_nonce_generator = lambda do |request|
    request.session[:csp] = true if request.session.id.blank?
    request.session.id.to_s
  end
  config.content_security_policy_nonce_directives = %w[script-src style-src]
  config.content_security_policy_nonce_auto = true
end

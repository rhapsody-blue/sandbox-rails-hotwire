# Renders error pages for config.exceptions_app. The exception has already been
# handled (and logged) by Rails, so this controller must not touch the database.
class ErrorsController < ApplicationController
  # Requests are re-dispatched here with their original method (e.g. a failed POST).
  skip_forgery_protection
  # Error pages are shown to signed-out visitors too.
  allow_unauthenticated_access

  def show
    status = params[:code].to_i
    status = 500 unless Rack::Utils::HTTP_STATUS_CODES.key?(status) && status >= 400

    if status == 404
      render :not_found, status: status, layout: "minimal", formats: :html
    else
      @retry_path = retry_path
      render :error, status: status, formats: :html
    end
  end

  private
    # The failed GET request's path, so "Retry" reloads it. Protocol-relative
    # paths ("//host") are rejected so the link cannot leave the app.
    def retry_path
      path = request.env["action_dispatch.original_path"]
      path if request.get? && path&.match?(%r{\A/(?!/)})
    end
end

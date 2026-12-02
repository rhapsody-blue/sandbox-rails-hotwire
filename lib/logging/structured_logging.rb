require "json"
require "logger"
require "time"
require "active_support"
require "active_support/logger"
require "active_support/tagged_logging"

# JSON logs on STDOUT: one object per line with `time`, `level`, `service`,
# and either `message` (plain Rails.logger calls) or the request fields
# produced by lograge (see config/initializers/lograge.rb).
#
# Loaded with `require` from config/application.rb because environment files
# build the logger before Zeitwerk is set up (lib/logging is excluded from
# autoloading).
module StructuredLogging
  SERVICE = "sandbox-rails-hotwire".freeze

  # A tagged logger that writes JSON lines to `io`.
  def self.logger(io)
    logger = ActiveSupport::Logger.new(io)
    logger.formatter = Formatter.new
    ActiveSupport::TaggedLogging.new(logger)
  end

  class Formatter < ::Logger::Formatter
    def call(severity, time, _progname, message)
      fields = message.is_a?(Hash) ? message : { message: message_text(message) }
      base = { time: time.utc.iso8601(3), level: severity.downcase, service: SERVICE }

      JSON.generate(base.merge(fields)) << "\n"
    end

    private
      def message_text(message)
        case message
        when String then message
        # Exception messages can contain secrets or submitted data: keep the type only.
        when Exception then message.class.name
        else message.inspect
        end
      end
  end

  # lograge `custom_options`: extra fields taken from the process_action event.
  def self.request_fields(event)
    payload = event.payload
    fields = { request_id: payload[:request]&.request_id }
    fields[:error_type] = payload[:exception].first if payload[:exception]
    fields.compact
  end

  # lograge `formatter`: returns a Hash, which Formatter turns into the JSON line.
  # Drops lograge's `error` ("Class: message", see request_fields for why) and the
  # query string, and logs server errors at the error level.
  def self.request_entry(data)
    entry = data.except(:error)
    entry[:path] = entry[:path].to_s.split("?", 2).first
    entry[:level] = "error" if entry[:status].to_i >= 500

    { message: "request" }.merge(entry)
  end
end

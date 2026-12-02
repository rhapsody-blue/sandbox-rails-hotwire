# One JSON line per request instead of Rails' multi-line request logs
# (Started / Processing / Rendered / Completed). Enabled wherever the logger is
# StructuredLogging's JSON logger (development and production); the test
# environment keeps Rails' default text log in log/test.log.
Rails.application.configure do
  config.lograge.enabled = !Rails.env.test?
  config.lograge.custom_options = StructuredLogging.method(:request_fields)
  config.lograge.formatter = StructuredLogging.method(:request_entry)
end

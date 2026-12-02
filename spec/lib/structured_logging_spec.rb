require "rails_helper"

RSpec.describe StructuredLogging do
  let(:io) { StringIO.new }
  let(:logger) { described_class.logger(io) }

  def lines
    io.string.lines.map { |line| JSON.parse(line) }
  end

  describe ".logger" do
    it "writes one JSON object per line with time, level, service, and message" do
      logger.info("hello")

      expect(lines.sole).to include(
        "level" => "info", "service" => "sandbox-rails-hotwire", "message" => "hello"
      )
      expect(Time.iso8601(lines.sole["time"])).to be_within(5).of(Time.current)
    end

    it "merges Hash messages into the entry" do
      logger.warn({ message: "request", status: 404 })

      expect(lines.sole).to include("level" => "warn", "message" => "request", "status" => 404)
    end

    it "logs only the class of an exception, not its message" do
      logger.error(RuntimeError.new("password=hunter2"))

      expect(lines.sole["message"]).to eq("RuntimeError")
      expect(io.string).not_to include("hunter2")
    end

    it "keeps tags in the message" do
      logger.tagged("ActiveJob") { logger.info("performed") }

      expect(lines.sole["message"]).to eq("[ActiveJob] performed")
    end
  end

  describe ".request_fields" do
    let(:request) { instance_double(ActionDispatch::Request, request_id: "req-1") }

    it "adds the request id" do
      event = ActiveSupport::Notifications::Event.new("process_action.action_controller", nil, nil, "1", { request: request })

      expect(described_class.request_fields(event)).to eq(request_id: "req-1")
    end

    it "adds the exception class without its message" do
      payload = { request: request, exception: [ "ActiveRecord::StatementInvalid", "PG::Error: secret SQL" ] }
      event = ActiveSupport::Notifications::Event.new("process_action.action_controller", nil, nil, "1", payload)

      expect(described_class.request_fields(event))
        .to eq(request_id: "req-1", error_type: "ActiveRecord::StatementInvalid")
    end
  end

  describe ".request_entry" do
    let(:data) { { method: "GET", path: "/tasks/1?token=abc", status: 200, duration: 1.2 } }

    it "removes the query string from the path" do
      expect(described_class.request_entry(data))
        .to eq(message: "request", method: "GET", path: "/tasks/1", status: 200, duration: 1.2)
    end

    it "drops lograge's error message and logs server errors at the error level" do
      entry = described_class.request_entry(data.merge(status: 500, error: "PG::Error: secret SQL"))

      expect(entry).to include(level: "error", status: 500)
      expect(entry).not_to have_key(:error)
    end
  end
end

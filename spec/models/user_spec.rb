require "rails_helper"

RSpec.describe User do
  it "normalizes the email address" do
    user = create(:user, email_address: "  Alice@Example.COM ")

    expect(user.email_address).to eq("alice@example.com")
  end

  it "requires a unique, well-formed email address" do
    create(:user, email_address: "alice@example.com")

    expect(build(:user, email_address: "ALICE@example.com")).not_to be_valid
    expect(build(:user, email_address: "not-an-email")).not_to be_valid
  end

  it "requires a password of at least 8 characters" do
    expect(build(:user, password: "short")).not_to be_valid
    expect(build(:user, password: "long enough")).to be_valid
  end

  it "is a regular user by default" do
    expect(create(:user)).to have_attributes(role: "user", admin?: false)
  end

  it "authenticates by email address and password" do
    user = create(:user, email_address: "alice@example.com", password: "password")

    expect(described_class.authenticate_by(email_address: "alice@example.com", password: "password")).to eq(user)
    expect(described_class.authenticate_by(email_address: "alice@example.com", password: "wrong-password")).to be_nil
  end
end

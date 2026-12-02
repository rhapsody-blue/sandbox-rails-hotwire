class User < ApplicationRecord
  PASSWORD_MIN_LENGTH = 8

  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :tasks, foreign_key: :owner_id, inverse_of: :owner, dependent: :destroy

  # "admin" users see and manage every task; "user" users only their own.
  enum :role, { user: "user", admin: "admin" }, default: :user, validate: true

  normalizes :email_address, with: ->(email) { email.strip.downcase }

  validates :email_address, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: PASSWORD_MIN_LENGTH }, allow_nil: true
end

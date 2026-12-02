class Task < ApplicationRecord
  TITLE_MAX_LENGTH = 200
  DESCRIPTION_MAX_LENGTH = 2000

  belongs_to :owner, class_name: "User", inverse_of: :tasks

  # Values are stored as upper-case strings, matching the other sandboxes.
  enum :status, { todo: "TODO", in_progress: "IN_PROGRESS", done: "DONE" }, default: :todo, validate: true
  # Not shown in the UI yet; kept in the schema for parity with the other sandboxes.
  enum :priority, { low: "LOW", medium: "MEDIUM", high: "HIGH" }, default: :medium, prefix: true, validate: true

  normalizes :title, with: ->(title) { title.strip }
  normalizes :description, with: ->(description) { description.presence }

  validates :title, presence: true, length: { maximum: TITLE_MAX_LENGTH }
  validates :description, length: { maximum: DESCRIPTION_MAX_LENGTH }

  scope :newest_first, -> { order(created_at: :desc) }

  # Authorization: the tasks a user may see and change. Admins get every task;
  # everyone else only their own, so other users' tasks behave like missing ones.
  scope :visible_to, ->(user) { user.admin? ? all : where(owner: user) }

  # Localized label for a status key, e.g. "In progress" for "in_progress".
  def self.human_status(status)
    human_attribute_name("status.#{status}")
  end
end

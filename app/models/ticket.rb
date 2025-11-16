class Ticket < ApplicationRecord
  belongs_to :reporter, class_name: "User", foreign_key: "reporter_id"
  belongs_to :assignee, class_name: "User", foreign_key: "assignee_id", optional: true

  validates :title, presence: true
  validates :description, presence: true
  validates :status, presence: true
  enum :status, { open: 0, in_progress: 1, resolved: 2, closed: 3 }
end

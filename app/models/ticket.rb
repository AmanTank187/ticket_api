class Ticket < ApplicationRecord
  belongs_to :reporter, class_name: "User", foreign_key: "reporter_id"
  belongs_to :assignee, class_name: "User", foreign_key: "assignee_id", optional: true
  has_many :comments, dependent: :destroy

  validates :title, presence: true
  validates :description, presence: true
  validates :status, presence: true
  validates :priority, presence: true

  enum :status, { open: 0, in_progress: 1, resolved: 2, closed: 3 }, default: :open
  enum :priority, { low: 0, medium: 1, high: 2 }, default: :medium

  before_save :update_ticket_to_closed
  before_save :check_status_transition

  def update_ticket_to_closed
    if will_save_change_to_closed_at?
      self.status = :closed
    end
  end

  def check_status_transition
    if will_save_change_to_status?
      from, to = status_change_to_be_saved
      TicketStatusTransitionValidator.validate!(from, to)
    end
  end
end

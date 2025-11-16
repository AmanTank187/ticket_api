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

  after_save :update_ticket_to_closed
  before_update :check_status_transition

  def update_ticket_to_closed
    if saved_change_to_closed_at?
      update(status: :closed)
    end
  end

  def check_status_transition
    if will_save_change_to_status?
      old_status, new_status = status_change_to_be_saved
      case old_status
      when "in_progress"
        unless [ "resolved", "closed" ].include?(new_status)
          raise ActiveModel::ValidationError.new(self), "Invalid status transition from #{old_status} to #{new_status}"
        end
      when "resolved"
        unless [ "resolved", "closed" ].include?(new_status)
          raise ActiveModel::ValidationError.new(self), "Invalid status transition from #{old_status} to #{new_status}"
        end
      when "closed"
        unless [ "in_progress", "resolved" ].include?(new_status)
          raise ActiveModel::ValidationError.new(self), "Invalid status transition from #{old_status} to #{new_status}"
        end
      end
    end
  end
end

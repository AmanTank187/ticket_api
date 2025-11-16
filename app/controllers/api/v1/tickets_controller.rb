class Api::V1::TicketsController < ApplicationController
  def create
    ticket = Ticket.new(ticket_params)
    ticket.reporter = current_user

    if ticket.save
      head :no_content
    end
  end

  private

  def ticket_params
    params.require(:ticket).permit(:title, :description, :priority, :assignee_id)
  end

  def current_user
    User.first
  end
end

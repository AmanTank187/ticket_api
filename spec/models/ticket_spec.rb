require 'rails_helper'

RSpec.describe Ticket, type: :model do
  before do
    @user = User.create(email: "aman@test.com", name: "aman")
  end
  it "ticket is valid with a reporter, title, description and status" do
    ticket = Ticket.new(reporter: @user, title: "New ticket", description: "New description", status: :open)
    expect(ticket).to be_valid
  end
end

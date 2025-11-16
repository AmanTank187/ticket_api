require 'rails_helper'

RSpec.describe Ticket, type: :model do
  before do
    @user = User.create(email: "aman@test.com", name: "aman")
  end
  it "ticket is invalid without a reporter and title" do
    ticket = Ticket.new(reporter: @user)
    expect(ticket).to be_invalid
  end

  it "ticket is valid with a reporter and title" do
    ticket = Ticket.new(reporter: @user, title: "New ticket")
    expect(ticket).to be_valid
  end
end

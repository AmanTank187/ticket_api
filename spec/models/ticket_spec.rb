require 'rails_helper'

RSpec.describe Ticket, type: :model do
  before do
    @user = User.create(email: "aman@test.com", name: "aman")
  end
  it "ticket is valid with a reporter, title, description, status and priority" do
    ticket = Ticket.new(reporter: @user, title: "New ticket", description: "New description", status: :open, priority: :low)
    expect(ticket).to be_valid
  end

  it "ticket is invalid with a reporter, title, description, status and priority" do
    ticket = Ticket.new(reporter: @user, title: "New ticket")
    expect(ticket).to be_invalid
  end

  it "A ticket belongs to a reporter" do
    ticket = Ticket.create(reporter: @user, title: "New ticket", description: "New description", status: :open)
    reporter = ticket.reporter
    expect(reporter).to eql(@user)
  end

  it "A ticket can have an assignee" do
    assignee_user = User.create(email: "assignee@test.com", name: "assignee")
    ticket = Ticket.create(reporter: @user, title: "New ticket", description: "New description", status: :open, assignee: assignee_user)
    assignee = ticket.assignee
    expect(assignee).to eql(assignee_user)
  end

  it "A ticket can have an optional closed at time" do
    Timecop.freeze do
      ticket = Ticket.create(reporter: @user, title: "New ticket", description: "New description", status: :open, priority: :low, closed_at: Time.now)
      expect(ticket.closed_at).to eql(Time.now)
    end
  end

  it "A ticket default status must be set to open" do
    ticket = Ticket.create(reporter: @user, title: "New ticket", description: "New description", priority: :low)
    expect(ticket.status).to eql("open")
  end

  it "A ticket default priority must be set to low" do
    ticket = Ticket.create(reporter: @user, title: "New ticket", description: "New description")
    expect(ticket.priority).to eql("low")
  end

  it "A ticket status is set to closed once a closed at time has been added" do
     ticket = Ticket.create!(reporter: @user, title: "New ticket", description: "New description", status: :open, priority: :low)
     expect(ticket.status).to eql("open")
     ticket.update!(closed_at: Time.now)
     ticket.reload
     expect(ticket.status).to eql("closed")
  end
end

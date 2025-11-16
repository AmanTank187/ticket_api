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

  it "A ticket default priority must be set to medium" do
    ticket = Ticket.create(reporter: @user, title: "New ticket", description: "New description")
    expect(ticket.priority).to eql("medium")
  end

  it "A ticket status is set to closed once a closed at time has been added" do
     ticket = Ticket.create!(reporter: @user, title: "New ticket", description: "New description", status: :open, priority: :low)
     expect(ticket.status).to eql("open")
     ticket.update!(closed_at: Time.now)
     ticket.reload
     expect(ticket.status).to eql("closed")
  end

  it "A user cannot transition from an in_progress status to open status" do
     ticket = Ticket.create!(reporter: @user, title: "New ticket", description: "New description", status: :in_progress, priority: :low)
     expect { ticket.update!(status: :open) }.to raise_error(ActiveModel::ValidationError).with_message(/Invalid status transition from in_progress to open/)
     expect(ticket.reload.status).to eql("in_progress")
  end

  it "A user can only transition from an in_progress status to resolved" do
     ticket = Ticket.create!(reporter: @user, title: "New ticket", description: "New description", status: :in_progress, priority: :low)
     ticket.update!(status: :resolved)
     expect(ticket.reload.status).to eql("resolved")
  end

  it "A user cannot transition from an resolved status to open status" do
     ticket = Ticket.create!(reporter: @user, title: "New ticket", description: "New description", status: :resolved, priority: :low)
     expect { ticket.update!(status: :open) }.to raise_error(ActiveModel::ValidationError).with_message(/Invalid status transition from resolved to open/)
     expect(ticket.reload.status).to eql("resolved")
  end

  it "A user can transition from an resolved status to closed status" do
     ticket = Ticket.create!(reporter: @user, title: "New ticket", description: "New description", status: :resolved, priority: :low)
     ticket.update!(status: :closed)
     expect(ticket.reload.status).to eql("closed")
  end

  it "A user cannot transition from an closed status to open status" do
     ticket = Ticket.create!(reporter: @user, title: "New ticket", description: "New description", status: :closed, priority: :low)
     expect { ticket.update!(status: :open) }.to raise_error(ActiveModel::ValidationError).with_message(/Invalid status transition from closed to open/)
     expect(ticket.reload.status).to eql("closed")
  end

  it "A user can transition from an closed status to resolved status" do
     ticket = Ticket.create!(reporter: @user, title: "New ticket", description: "New description", status: :closed, priority: :low)
     ticket.update!(status: :resolved)
     expect(ticket.reload.status).to eql("resolved")
  end

  it "A ticket has many comemnts" do
    ticket = Ticket.create(reporter: @user, title: "New ticket", description: "New description", status: :closed, priority: :low)
    Comment.create(ticket: ticket, user: @user, body: "text")
    Comment.create(ticket: ticket, user: @user, body: "new text")
    expect(ticket.comments.length).to eql(2)
  end

  it "When a ticket is deleted, so are the comments" do
    ticket = Ticket.create(reporter: @user, title: "New ticket", description: "New description", status: :closed, priority: :low)
    Comment.create(ticket: ticket, user: @user, body: "text")
    Comment.create(ticket: ticket, user: @user, body: "new text")
    ticket.destroy!
    expect(Comment
    .all.count).to eql(0)
  end
end

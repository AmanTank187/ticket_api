require 'rails_helper'

RSpec.describe Comment, type: :model do
  before do
    @user = User.create(email: "aman@test.com", name: "aman")
    @ticket = Ticket.create!(reporter: @user, title: "New ticket", description: "New description", status: :closed, priority: :low)
  end
  it "Comment is invalid without a ticket" do
    comment = Comment.new(user: @user, body: "text")
    expect(comment).to be_invalid
  end

  it "Comment is invalid without a user" do
    comment = Comment.new(ticket: @ticket, body: "text")
    expect(comment).to be_invalid
  end

  it "Comment is invalid without a description" do
    comment = Comment.new(ticket: @ticket, user: @user)
    expect(comment).to be_invalid
  end

  it "Comment is valid with a ticket, user and body" do
    comment = Comment.new(user: @user, ticket: @ticket, body: "text")
    expect(comment).to be_valid
  end
end

require 'rails_helper'

RSpec.describe "Api::V1::Tickets", type: :request do
  describe "POST /create" do
    before do
      @user = User.create(email: "aman@test.com", name: "aman")
    end
    it "Ticket should be persisted when posting ticket params" do
      post api_v1_tickets_url, params: { ticket: {
                                                title: "Login is broken",
                                                description: "I can't log in",
                                                priority: "high"
                                              }
                                    }
      expect(response).to have_http_status(204)
      expect(Ticket.last.title).to eql("Login is broken")
    end
  end
end

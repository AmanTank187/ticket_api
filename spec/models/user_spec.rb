require 'rails_helper'

RSpec.describe User, type: :model do
  it 'User is not valid without an email' do
    user = User.new
    expect(user).to be_invalid
  end

  it 'User is not valid without an email' do
    user = User.new(email: "aman@test.com")
    expect(user).to be_valid
  end
end

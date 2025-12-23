require "rails_helper"

RSpec.describe TicketStatusTransitionValidator do
  describe ".validate!" do
    it "does not raise an error when transition from open to any status" do
      expect { described_class.validate!("open", "in_progress") }.not_to raise_error
    end

    it "does not raise an error when transition from in progress to resolved" do
      expect { described_class.validate!("in_progress", "resolved") }.not_to raise_error
    end

    it "raises an error when transition from in progress to open" do
      expect { described_class.validate!("in_progress", "open") }.to raise_error
    end

    it "does not raise an error when transition from resolved to closed" do
      expect { described_class.validate!("resolved", "closed") }.not_to raise_error
    end

    it "raises an error when transition from resolved to open" do
      expect { described_class.validate!("resolved", "open") }.to raise_error
    end

    it "does not raise an error when transition from closed to resolved" do
      expect { described_class.validate!("closed", "resolved") }.not_to raise_error
    end

    it "raises an error when transition from closed to open" do
      expect { described_class.validate!("closed", "open") }.to raise_error
    end
  end
end

class InvalidStatusTransition < StandardError; end

class TicketStatusTransitionValidator
  def self.validate!(from, to)
    new(from, to).validate!
  end

  def initialize(from, to)
    @from = from
    @to = to
  end

  def validate!
    return true if validate_transition?
    raise InvalidStatusTransition, "Invalid status transition from #{@from} to #{@to}"
  end

  private

  def validate_transition?
    return false if @from.present? && @to == "open"
    true
  end
end

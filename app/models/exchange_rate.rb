# frozen_string_literal: true

class ExchangeRate
  include ActiveModel::Model

  attr_reader :source, :destination, :rate, :currency_class

  validates :source, :destination, :rate, presence: true, allow_nil: false
  validate :parameter_types_are_valid

  def initialize(source:, destination:, rate:)
    @source = source
    @destination = destination
    @rate = normalize_rate(rate)
  end

  def ==(other)
    other.is_a?(ExchangeRate) &&
      source == other.source &&
      destination == other.destination &&
      rate == other.rate
  end

  alias eql? ==

  def hash
    [ source, destination, rate ].hash
  end

  def inspect
    "#<ExchangeRate source=#{source},destination=#{destination},rate=#{rate.to_s('F')}>"
  end

  def to_s
    "#{source}/#{destination}: #{rate.to_s('F')}"
  end

  private

    def normalize_rate(value)
      return value if value.is_a?(BigDecimal)
      return nil if value.nil?

      BigDecimal(value.to_s)
    rescue ArgumentError, TypeError
      value
    end

  def parameter_types_are_valid
    currency_is_valid(:source, source)
    currency_is_valid(:destination, destination)
    errors.add(:rate, "must be a BigDecimal") unless rate.is_a?(BigDecimal)
  end


  def currency_is_valid(attribute, currency)
    unless currency.is_a?(Currency)
      errors.add(attribute, "must be a Currency")
      return
    end

    # Only proceed if it is a Currency
    return if currency.valid?

    # Add all validation errors from the Currency instance
    currency.errors.each do |attribute_name, message|
      errors.add(attribute, message)
    end
  end

end

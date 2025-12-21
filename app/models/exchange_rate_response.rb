# frozen_string_literal: true

class ExchangeRateResponse
  def initialize(rates:)
    raise ExchangeRateErrors::InvalidParameterError, "rates is required" if rates.nil?
    raise ExchangeRateErrors::InvalidParameterError, "rates needs to be an array" unless rates.is_a? Array
    @rates = rates
  end

  def as_json(*)
    {
      rates: @rates.map { |r| { source: r.source.code, destination: r.destination.code, rate: r.rate.to_s } }
    }
  end
end

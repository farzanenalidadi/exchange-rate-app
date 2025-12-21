# frozen_string_literal: true

module ExchangeService
  class RateService < BaseRateService
    include Logging::Loggable

    def initialize(provider)
      super(provider)
    end

    protected

    def fetch_rates
      @provider.fetch_rates
    end
  end
end


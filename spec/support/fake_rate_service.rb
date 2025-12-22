# frozen_string_literal: true

class FakeRateService < ExchangeService::BaseRateService
  def initialize(provider) end

  def call(currency_codes_input:) end
end

class FallbackRateService < ExchangeService::BaseRateService
  def initialize(provider) end

  def call(currency_codes_input:) end
end

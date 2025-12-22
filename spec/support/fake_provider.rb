# frozen_string_literal: true

class FakeProvider < ExchangeService::Provider::BaseProvider
  def initialize(url)
    super(url)
  end

  def fetch_rates
    {
      valid_for: Time.zone.today,
      rates: {}
    }
  end
end

class TestProvider < ExchangeService::Provider::BaseProvider
  def initialize(url)
    super(url)
  end

  def fetch_rates
    resp = {}
    resp["USD"] = BigDecimal("1.23")
    resp["EUR"] = BigDecimal("1.25")
    {
      valid_for: Time.zone.today,
      rates: resp
    }
  end
end

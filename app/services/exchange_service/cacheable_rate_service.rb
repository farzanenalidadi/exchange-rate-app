# frozen_string_literal: true

module ExchangeService
  class CacheableRateService < BaseCacheableRateService
    include Logging::Loggable

    def initialize(provider)
      super(provider)
    end

    protected

    def cache_policy(response)
      validate_provider_response!(response)
      ExchangeService::Caching::CachingPolicyFactory.build(response[:valid_for])
    end

    def rates_from_provider
      @provider.fetch_rates
    end
  end
end

# frozen_string_literal: true

module ExchangeService
  module Provider
    class ProviderFactory < Factories::Base
      class << self
        protected

        def create_instance!
          Rails.configuration.exchange_rate_provider.constantize.new(Rails.configuration.exchange_rate_provider_url)
        end

        def create_fallback_instance!
          Rails.configuration.exchange_rate_fallback_provider.constantize.new
        end

        def on_instance_creation_failed(e)
          log.error(
            "failed to create the exchange rate provider, using fallback provider",
            error: e.class.name,
            message: e.message,
            exchange_rate_provider: Rails.configuration.exchange_rate_provider,
            provider_url: Rails.configuration.exchange_rate_provider_url,
            fallback_provider: Rails.configuration.exchange_rate_fallback_provider
          )
        end
      end
    end
  end
end

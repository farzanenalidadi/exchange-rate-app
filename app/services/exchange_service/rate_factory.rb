# frozen_string_literal: true

module ExchangeService
  class RateFactory < Factories::Base
    class << self
      protected

      def create_instance!
        provider = ::ExchangeService::Provider::ProviderFactory.build
        Rails.configuration.exchange_rate_service.constantize.new(provider)
      end

      def create_fallback_instance!
        provider = ::ExchangeService::Provider::ProviderFactory.build_fallback_instance!
        Rails.configuration.exchange_rate_fallback_service.constantize.new(provider)
      end

      def on_instance_creation_failed(e)
        log.error(
          "failed to create the rate service, using fallback provider",
          error: e.class.name,
          message: e.message
        )
      end
    end
  end
end

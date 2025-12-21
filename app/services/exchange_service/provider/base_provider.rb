# frozen_string_literal: true

module ExchangeService
  module Provider
    class BaseProvider

      FALLBACK_RESPONSE = {
        valid_for: Time.zone.today - 10.years,
        rates: {}
      }.freeze

      def initialize(url)
        @api_uri = HttpUrlValidator.validate!(url)
      end

      def fetch_rates
        raise NotImplementedError,
              "#{self.class} must implement #fetch_rates(currencies:)"
      end
    end
  end
end

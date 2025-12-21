# frozen_string_literal: true

require "net/http"
require "json"

module ExchangeService
  module Provider
    class CnbProvider < BaseProvider
      include Logging::Loggable

      HTTP_TIMEOUT = 5

      def initialize(url)
        super(url)
      end

      def fetch_rates
        uri = @api_uri

        log.info("fetching exchange rates", provider: self.class.name, url: uri.to_s)

        resp = fetch_http!(uri)

        rates_hash = json_to_rates_hash(resp)

        valid_for = json_to_valid_for(resp)

        log.debug("rates from the remote endpoint", rates: rates_hash)

        {
          valid_for: valid_for,
          rates: rates_hash
        }

      rescue StandardError => e
        log.error(
          "failed to fetch exchange rates",
          provider: self.class.name,
          url: @api_uri,
          error: e.class.name,
          message: e.message
        )
        nil
      end

      private


      def fetch_http!(uri)
        Net::HTTP.start(
          uri.host,
          uri.port,
          use_ssl: uri.scheme == "https",
          open_timeout: HTTP_TIMEOUT,
          read_timeout: HTTP_TIMEOUT
        ) do |http|
          response = http.get(uri.request_uri)

          case response
          when Net::HTTPSuccess
            JSON.parse(response.body)
          when Net::HTTPRedirection
            fetch_http!(HttpUrlValidator.validate!(response["location"]))
          else
            raise ExchangeRateErrors::HttpError, "got response with status: #{response.code} from CNB API"
          end
        end
      end

      def json_to_rates_hash(data)
        rates = data.fetch("rates") do
          raise ExchangeRateErrors::MissingKeyError, "missing 'rates' key in CNB response"
        end
        rates.each_with_object({}) do |rate_data, acc|
          acc[rate_data.fetch("currencyCode").upcase] =
            BigDecimal(rate_data.fetch("rate").to_s) /
            BigDecimal(rate_data.fetch("amount").to_s)
        end
      end

      def json_to_valid_for(data)
        rates = data.fetch("rates") do
          raise ExchangeRateErrors::MissingKeyError, "missing 'rates' key in CNB response"
        end
        Date.parse(rates.first.fetch("validFor"))
      end
    end
  end
end

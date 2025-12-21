# frozen_string_literal: true

require "uri"

class HttpUrlValidator
  class << self
    def validate!(url)
      uri = URI(url)

      unless (uri.is_a?(URI::HTTP) || uri.is_a?(URI::HTTPS)) && uri.host.present?
        raise ExchangeRateErrors::InvalidParameterError, "invalid http/https URL: #{url}"
      end

      uri
    rescue URI::InvalidURIError, ArgumentError
      raise ExchangeRateErrors::InvalidParameterError, "invalid http/https URL: #{url}"
    end
  end
end

# frozen_string_literal: true

module ExchangeRateErrors
  class InvalidParameterError < StandardError; end
  class InvalidTypeError < StandardError; end
  class InvalidProviderResponseError < StandardError; end
  class InvalidProviderTypeError < StandardError; end
  class HttpError < StandardError; end
  class MissingKeyError < StandardError; end
end

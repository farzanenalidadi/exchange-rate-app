# frozen_string_literal: true

class ExchangeService::BaseRateService
  include Logging::Loggable

  def initialize(provider)
    validate_provider!(provider)
    @provider = provider
  end

  def call(currency_codes_input:)
    currencies = build_currencies(parse_currency_codes_input!(currency_codes_input))

    if currencies.empty?
      log.info("no currencies has been provided #{currency_codes_input}")
      return []
    end

    log.info("fetching rates from the remote provider")

    result = fetch_rates

    validate_provider_response!(result)

    exchange_rates = build_exchange_rates(currencies, result[:rates])

    log.debug("exchange rates", valid_for: result[:valid_for], rates: result[:rates], currencies: currencies, exchange_rates: exchange_rates)

    exchange_rates

  rescue => e
    log.error("error while creating the exchange rates",
              error: e.class.name,
              message: e.message,
              provider: @provider,
              currency_codes_input: currency_codes_input)
    []
  end

  protected

  def fetch_rates
    raise NotImplementedError, "not implemented"
  end

  # -------------------------
  # Validation
  # -------------------------

  def validate_provider!(provider)
    if provider.nil?
      raise ExchangeRateErrors::InvalidParameterError, "exchange_rate_provider is required"
    end

    return if provider.is_a?(::ExchangeService::Provider::BaseProvider)
    raise ExchangeRateErrors::InvalidProviderTypeError,
          "exchange_rate_provider must be an instance of #{::ExchangeService::Provider::BaseProvider} "
  end

  def validate_currency_codes_input!(input)
    return unless input.nil? || input.strip.empty?
    log.error("currency codes input parameter is missing or empty")
    raise ExchangeRateErrors::InvalidParameterError,
          "currency codes input parameter must be a comma-separated string"
  end

  def validate_provider_response!(response)
    raise ::ExchangeRateErrors::InvalidProviderResponseError, "invalid response from the provide side, response: nil" if response.nil?
    raise ::ExchangeRateErrors::InvalidProviderResponseError, "missing #{:valid_for} key in the provider response, response: #{response}" if !response.key?(:valid_for) || response[:valid_for].nil?
    raise ::ExchangeRateErrors::InvalidTypeError, "expecting #{response[:valid_for]} to be a #{Date}, response: #{response}" unless response[:valid_for].is_a?(Date)
    raise ::ExchangeRateErrors::InvalidProviderResponseError, "missing #{:rates} key in the provider response, response: #{response}" if !response.key?(:rates) || response[:rates].nil?
    raise ::ExchangeRateErrors::InvalidTypeError, "expecting #{response[:rates]} to be a #{Hash}, response: #{response}" unless response[:rates].is_a?(Hash)
  end

  # -------------------------
  # Parsing
  # -------------------------
  def parse_currency_codes_input!(input)
    validate_currency_codes_input!(input)

    input
      .split(",")
      .map { |code| code.strip.upcase }
      .reject(&:empty?)
      .to_set
  end

  def build_currencies(codes)
    codes.each_with_object([]) do |code, result|
      currency = Currency.new(code: code)

      if currency.valid?
        result << currency
      else
        log.warn("dropping invalid currency", code: code)
      end
    end
  end

  def build_exchange_rates(currencies, rates)
    currencies.filter_map do |currency|
      rate = rates[currency.code]
      next unless rate

      ExchangeRate.new(
        source: currency,
        destination: Currency.czk,
        rate: rate
      )

    end
  end
end

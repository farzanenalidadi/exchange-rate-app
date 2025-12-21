# frozen_string_literal: true

class ExchangeService::Caching::CnbCachingPolicy < Caching::Policy
  include Logging::Loggable

  PUBLISH_HOUR = 14
  PUBLISH_MIN = 30
  TIME_ZONE = "Europe/Prague".freeze

  def initialize(valid_for)
    validate_date!(valid_for)
    @valid_for = valid_for
  rescue StandardError => e
    log.error("error during initializing caching policy", error: e.class, message: e.message.to_s)
    @valid_for = Date.current
                     .prev_day
                     .to_time
                     .change(hour: PUBLISH_HOUR, min: PUBLISH_MIN).in_time_zone(TIME_ZONE)
  end

  def cacheable?
    @valid_for.in_time_zone(TIME_ZONE) >= Date.current.in_time_zone(TIME_ZONE)
  end

  def cache_key
    "exchange_rates:cnb:#{@valid_for.iso8601}"
  end

  def expires_in
    return 5.minutes unless cacheable?
    next_date - Time.current.in_time_zone(TIME_ZONE)
  end

  private

  def next_date
    @valid_for
      .next_day
      .to_time
      .change(hour: PUBLISH_HOUR, min: PUBLISH_MIN)
      .in_time_zone(TIME_ZONE)
  end

  def validate_date!(valid_for)
    return if valid_for.is_a?(Date)
    raise "invalid date parameter: #{valid_for}"
  end
end

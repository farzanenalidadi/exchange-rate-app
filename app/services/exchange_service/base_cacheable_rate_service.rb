# frozen_string_literal: true

module ExchangeService
  class BaseCacheableRateService < BaseRateService
    private

      def fetch_rates
        cached = read_latest

        log.debug("using cached data ") unless cached.nil?

        return cached if cached

        log.info("cache missed, continue fetching data from the provider")

        result = rates_from_provider

        policy = cache_policy(result)

        write_cache(result, policy)

        result

      rescue StandardError => e
        log.error("error while reading/fetching from cache/provider, using stale cache data as a fallback",
                  error: e,
                  message: e.message,
                  )
        read_stale
      end

    def write_cache(result, policy)
      if policy.cacheable?
        write_current(result, policy)
      else
        write_stale(result, policy)
      end
    end

    def write_current(result, policy)
      log.debug("cache the result with the key: #{policy.cache_key}")
      Rails.cache.write(policy.cache_key, result, expires_in: policy.expires_in)
      Rails.cache.write(stale_key, policy.cache_key, expires_in: 7.days)
      Rails.cache.write(latest_key, policy.cache_key, expires_in: 7.days)
    end

    def write_stale(result, policy)
      log.debug("cache the stale result with the key: #{policy.cache_key}")
      Rails.cache.write(policy.cache_key, result, expires_in: policy.expires_in)
      Rails.cache.write(stale_key, policy.cache_key, expires_in: 7.days)
    end

    def read_stale
      log.debug("start reading the stale cache using stale key: #{stale_key}")
      read_pointer(stale_key)
    end

    def read_latest
      log.debug("start reading the cache using latest key: #{latest_key}")
      read_pointer(latest_key)
    end

    def read_pointer(pointer_key)
      key = Rails.cache.read(pointer_key)
      if key.nil?
        log.debug("missed the value for the cache pointer key : #{pointer_key}") if key.nil?
        nil
      else
        value = Rails.cache.read(key)
        if value.nil?
          log.debug("missed the value for the cache key: #{pointer_key}") if key.nil?
          nil
        else
          value
        end
      end
    end

    protected

      def rates_from_provider
        raise NotImplementedError, "not implemented"
      end

    def cache_policy(result)
      raise NotImplementedError, "not implemented"
    end

    def latest_key
      "exchange_rates:#{@provider.class.name}:latest"
    end

    def stale_key
      "exchange_rates:#{@provider.class.name}:stale"
    end
  end
end

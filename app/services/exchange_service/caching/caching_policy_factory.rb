# frozen_string_literal: true

module ExchangeService
  module Caching
    class CachingPolicyFactory
      class << self
        include Logging::Loggable

        def build(options)
          Rails.configuration.caching_policy.constantize.new(options)
        end
      end
    end
  end
end

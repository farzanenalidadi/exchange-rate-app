# frozen_string_literal: true

require "net/http"
require "json"

module ExchangeService
  module Provider
    class FallbackProvider < BaseProvider
      include Logging::Loggable

      def initialize
        super("http://fallback")
      end

      def fetch_rates
        BaseProvider::FALLBACK_RESPONSE
      end

      private
    end
  end
end

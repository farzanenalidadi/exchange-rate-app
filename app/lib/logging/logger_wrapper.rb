# frozen_string_literal: true

module Logging
  module LoggerWrapper
    extend self

    def info(message = nil, **context)
      logger.info(build_log_entry(message, context))
    end

    def debug(message = nil, **context)
      logger.debug(build_log_entry(message, context))
    end

    def warn(message = nil, **context)
      logger.warn(build_log_entry(message, context))
    end

    def error(message = nil, **context)
      logger.error(build_log_entry(message, context))
    end

    private

    def logger
      Rails.logger
    end

    def build_log_entry(message, context)
      parts = []

      parts << message.to_s.strip unless blank?(message)

      context.each do |key, value|
        parts << "#{key}=#{format_value(value)}"
      end

      parts.join(" | ")
    end

    def format_value(value)
      case value
      when Array
        value.join(",")
      when Hash
        value.to_json
      else
        value.to_s
      end
    end

    def blank?(value)
      value.nil? || (value.respond_to?(:empty?) && value.empty?)
    end
  end
end

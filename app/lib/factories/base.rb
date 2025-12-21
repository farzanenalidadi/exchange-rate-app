# frozen_string_literal: true

module Factories
  class Base
    class << self
      include Logging::Loggable

      def build
        return @instance if @instance
        mutex.synchronize do
          unless @instance.nil?
            return @instance
          end
          @instance ||= create_instance!
        rescue StandardError => e
          on_instance_creation_failed(e)
          @instance ||= create_fallback_instance!
        end
      end

      def build_fallback_instance!
        create_fallback_instance!
      end

      def reset!
        @instance = nil
      end

      protected

      def on_instance_creation_failed(e)
        log.error(
          "failed to create the instance",
          error: e.class.name,
          message: e.message
        )
      end

      def create_instance!
        raise NotImplementedError, "needs to be implemented in #{self.class}"
      end

      def create_fallback_instance!
        raise NotImplementedError, "needs to be implemented in #{self.class}"
      end

      private

      def mutex
        @mutex ||= Mutex.new
      end
    end
  end
end

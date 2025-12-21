# frozen_string_literal: true

module Logging
  module Loggable
    def log
      LoggerWrapper
    end
  end
end

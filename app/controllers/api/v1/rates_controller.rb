# frozen_string_literal: true

class Api::V1::RatesController < ApplicationController
  include Logging::Loggable

  def index
    service = ExchangeService::RateFactory.build
    rates = service.call(currency_codes_input: params[:currencies])
    render json: ExchangeRateResponse.new(rates: rates)
    # render json: ExchangeRateSerializer.new(rates).serializable_hash

  end
end

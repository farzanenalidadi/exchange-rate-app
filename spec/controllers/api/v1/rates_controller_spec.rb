# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Api::V1::RatesController, type: :controller do
  let(:mock_service) { instance_double(ExchangeService::RateService) }
  let(:usd_rate) do
    ExchangeRate.new(
      source: Currency.new(code: 'USD'),
      destination: Currency.new(code: 'CZK'),
      rate: BigDecimal('23.456')
    )
  end
  let(:eur_rate) do
    ExchangeRate.new(
      source: Currency.new(code: 'EUR'),
      destination: Currency.new(code: 'CZK'),
      rate: BigDecimal('25.789')
    )
  end

  before do
    allow(ExchangeService::RateFactory).to receive(:build).and_return(mock_service)
  end

  describe 'GET #index' do
    context 'when a get request is received' do
      before do
        allow(mock_service).to receive(:call)
                                 .with(currency_codes_input: 'USD,EUR')
                                 .and_return([usd_rate, eur_rate])

        allow(mock_service).to receive(:call)
                                 .with(currency_codes_input: 'INVALID')
                                 .and_return([])

        allow(mock_service).to receive(:call)
                                 .with(currency_codes_input: nil)
                                 .and_return([])
      end

      it 'should returns http success' do
        get :index, params: { currencies: 'USD,EUR' }

        json_response = JSON.parse(response.body)

        expect(response).to have_http_status(:success)
        expect(response.content_type).to include('application/json')
        expect(json_response).to have_key('rates')
        expect(json_response['rates']).to be_an(Array)
        expect(json_response['rates'].size).to eq(2)
        expect(json_response['rates'].first).to have_key('source')
        expect(json_response['rates'].first).to have_key('destination')
        expect(json_response['rates'].first).to have_key('rate')
      end

      it 'should return empty rates with OK status if the currencies is empty or invalid' do
        get :index, params: { currencies: 'INVALID' }

        json_response = JSON.parse(response.body)
        expect(json_response['rates']).to eq([])

      end

      it 'should return success when missing the query parameter' do
        get :index

        expect(response).to have_http_status(:success)
      end

    end
  end
end

# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ExchangeService::Provider::CnbProvider do
  subject(:provider) { described_class.new(api_url) }

  let(:api_url) { 'http://api.cnb.cz/cnbapi/exrates/daily?lang=EN' }
  let(:cnb_response_body) do
    {
      "rates" => [
        {
          "currencyCode" => "USD",
          "rate" => "23.456",
          "amount" => "1",
          "validFor" => "2025-12-19"
        },
        {
          "currencyCode" => "EUR",
          "rate" => "51.578",
          "amount" => "2",
          "validFor" => "2025-12-19"
        },
        {
          "currencyCode" => "GBP",
          "rate" => "29.123",
          "amount" => "1",
          "validFor" => "2025-12-19"
        }
      ]
    }
  end

  before do
    allow(Logging::LoggerWrapper).to receive(:info)
    allow(Logging::LoggerWrapper).to receive(:debug)
    allow(Logging::LoggerWrapper).to receive(:error)
  end

  describe 'validation' do
    context 'when provider url is invalid' do
      it 'raiseses an error' do
        expect { described_class.new('invalid-url') }
          .to raise_error(ExchangeRateErrors::InvalidParameterError)
      end
    end
  end

  describe '#fetch_rates' do
    let(:http_client) { instance_double(Net::HTTP) }
    let(:response) do
      Net::HTTPOK.new('1.1', '200', 'OK').tap do |response|
        allow(response).to receive(:body).and_return(cnb_response_body.to_json)
      end
    end

    before do
      allow(Net::HTTP).to receive(:start).and_yield(http_client)
      allow(http_client).to receive(:get).and_return(response)
    end

    context 'when receives a response with http 200 status' do
      it 'returns a hash with valid_for and rates' do
        result = provider.fetch_rates
        expect(result).to have_key(:valid_for)
        expect(result).to have_key(:rates)
        expect(result[:valid_for]).to eq(Date.new(2025, 12, 19))
        expect(result[:rates].keys).to contain_exactly('USD', 'EUR', 'GBP')
      end

      it 'calculates the rate based on the received amount and rate fields' do
        result = provider.fetch_rates
        expect(result[:rates]['EUR']).to eq(BigDecimal('51.578') / BigDecimal('2'))
      end
    end

    context 'when http timeout happens' do
      before do
        allow(Net::HTTP).to receive(:start).and_raise(Net::OpenTimeout)
      end

      it 'returnses nil' do
        expect(provider.fetch_rates).to be_nil
      end
    end

    context 'when receives an http error response' do
      let(:response) { instance_double(Net::HTTPNotFound, code: '404') }

      it 'returnses nil' do
        expect(provider.fetch_rates).to be_nil
      end
    end

    context 'when receives an http redirection response' do
      let(:redirection_http_client) { instance_double(Net::HTTP) }
      let(:location) { 'http://new-location.com/api' }

      before do
        redirection_response = Net::HTTPMovedPermanently.new('1.1', '301', 'Moved').tap do |response|
          allow(response).to receive(:[]).with("location").and_return(location)
        end
        allow(http_client).to receive(:get).and_return(redirection_response)
        allow(Net::HTTP).to receive(:start)
          .with('new-location.com', anything, anything)
          .and_yield(redirection_http_client)
        allow(redirection_http_client).to receive(:get).and_return(response)
      end

      it 'returns a hash with valid_for and rates' do
        result = provider.fetch_rates
        expect(result).to have_key(:valid_for)
        expect(result).to have_key(:rates)
        expect(result[:valid_for]).to eq(Date.new(2025, 12, 19))
        expect(result[:rates].keys).to contain_exactly('USD', 'EUR', 'GBP')
      end
    end

    context 'when location is invalid' do
      let(:redirection_http_client) { instance_double(Net::HTTP) }
      let(:location) { 'ftp://new-location.com/api' }

      before do
        redirection_response = Net::HTTPMovedPermanently.new('1.1', '301', 'Moved').tap do |response|
          allow(response).to receive(:[]).with("location").and_return(location)
        end
        allow(http_client).to receive(:get).and_return(redirection_response)
        allow(Net::HTTP).to receive(:start)
          .with('new-location.com', anything, anything)
          .and_yield(redirection_http_client)
        allow(redirection_http_client).to receive(:get).and_return(response)
      end

      it 'returns nil' do
        expect(provider.fetch_rates).to be_nil
      end
    end

    context 'when the response body is an invalid json string' do
      before do
        allow(response).to receive(:body).and_return('invalid json')
      end

      it 'returns nil' do
        expect(provider.fetch_rates).to be_nil
      end
    end

    context 'when the json response missing the required attributes' do
      before do
        allow(response).to receive(:body).and_return({ "data" => [] }.to_json)
      end

      it 'returnses nil' do
        expect(provider.fetch_rates).to be_nil
      end
    end

    context 'when the json response has empty data' do
      before do
        allow(response).to receive(:body).and_return({ "rates" => [] }.to_json)
      end

      it 'returns nil' do
        expect(provider.fetch_rates).to be_nil
      end
    end
  end
end

# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ExchangeService::CacheableRateService do
  subject(:service) { described_class.new(provider) }

  let(:provider) { FakeProvider.new('http://test.example.com') }
  let(:provider_response) do
    {
      valid_for: Date.current,
      rates: {
        'USD' => BigDecimal('23.456'),
        'EUR' => BigDecimal('25.789')
      }
    }
  end

  let(:provider_response_stale) do
    {
      valid_for: Date.current - 1.day,
      rates: {
        'USD' => BigDecimal('23.456'),
        'EUR' => BigDecimal('25.789')
      }
    }
  end

  before do
    allow(Rails.cache).to receive(:write).and_call_original
    allow(Rails.cache).to receive(:read).and_call_original
    allow(provider).to receive(:fetch_rates).and_return(provider_response)
    Rails.cache.clear
  end


  describe '#call' do

    context 'when the data is cacheable' do
      before do
        service.call(currency_codes_input: 'USD,EUR')
        allow(provider).to receive(:fetch_rates).and_return(provider_response)
      end
      it 'should return the response based on the cached data' do
        cached_result = service.call(currency_codes_input: 'USD,EUR')
        expect(cached_result).not_to be_empty
        expect(cached_result.size).to eq(2)
        expect(provider).to have_received(:fetch_rates).once
      end

      it 'should return the response based on the cached data even if the provider is not available' do
        allow(provider).to receive(:fetch_rates).and_raise(StandardError,'Something went wrong')
        cached_result = service.call(currency_codes_input: 'USD,EUR')
        expect(cached_result).not_to be_empty
        expect(cached_result.size).to eq(2)
        expect(provider).to have_received(:fetch_rates).once
      end
    end

    context 'when the provider sends data but it is not cacheable' do
      before do
        allow(provider).to receive(:fetch_rates).and_return(provider_response_stale)
        service.call(currency_codes_input: 'USD,EUR')
      end
      it 'should return the exchanges based on the received provider response and update the stale cache' do
        result = service.call(currency_codes_input: 'USD,EUR')
        expect(result).not_to be_empty
        expect(result.size).to eq(2)
        expect(Rails.cache).to have_received(:write).exactly(4).times
      end

      it 'should return the exchanges based on the stale cache when the provider data is not available anymore' do
        result = service.call(currency_codes_input: 'USD,EUR')
        expect(result).not_to be_empty
        expect(result.size).to eq(2)
        allow(provider).to receive(:fetch_rates).and_raise(StandardError, 'Something went wrong')
        result = service.call(currency_codes_input: 'USD,EUR')
        expect(result).not_to be_empty
        expect(result.size).to eq(2)
        expect(Rails.cache).to have_received(:write).exactly(4).times
      end
    end

    context 'when the data is cached and the further requests to the provider fails' do
      it 'should return exchange rates based on the staled cache data' do
        result = service.call(currency_codes_input: 'USD,EUR')
        allow(provider).to receive(:fetch_rates).and_raise(StandardError, 'Network timeout')
        staled_result = service.call(currency_codes_input: 'USD,EUR')
        expect(staled_result).not_to be_empty
        expect(staled_result.size).to eq(2)
        expect(staled_result).to eq(result)
      end
    end

    context 'when the data is cached and the provider return an invalid response' do
      it 'should return exchange rates based on the stale cache data' do
        result = service.call(currency_codes_input: 'USD,EUR')
        allow(provider).to receive(:fetch_rates).and_return({invalid_attribute:'value'})
        staled_result = service.call(currency_codes_input: 'USD,EUR')
        expect(staled_result).not_to be_empty
        expect(staled_result.size).to eq(2)
        expect(staled_result).to eq(result)
      end
    end

  end
end

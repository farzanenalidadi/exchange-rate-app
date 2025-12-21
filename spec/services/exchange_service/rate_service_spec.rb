# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ExchangeService::RateService do
  subject(:service) { described_class.new(provider) }

  let(:provider) { FakeProvider.new('http://fake-api.example.com') }

  describe 'validation' do
    context 'when the provider is valid' do
      it 'should create the service instance' do
        expect(service).to be_a(described_class)
      end
    end

    context 'when the provider is nil or its type is invalid' do
      it 'should raise an error' do
        expect { described_class.new(nil) }
          .to raise_error(ExchangeRateErrors::InvalidParameterError, 'exchange_rate_provider is required')

        expect { described_class.new('InvalidProviderType') }
          .to raise_error(ExchangeRateErrors::InvalidProviderTypeError)
      end
    end
  end

  describe '#call' do
    let(:provider_response) do
      {
        valid_for: Date.new(2025, 12, 19),
        rates: {
          'USD' => BigDecimal('23.456'),
          'EUR' => BigDecimal('25.789'),
          'GBP' => BigDecimal('29.123')
        }
      }
    end

    let(:currency_codes) { 'USD,EUR,GBP' }

    before do
      allow(provider).to receive(:fetch_rates).and_return(provider_response)
    end

    context 'when the currency codes are provided' do
      it 'should returns an array of exchange rates' do
        result = service.call(currency_codes_input: currency_codes)
        expect(result).to be_an(Array)
        expect(result.size).to eq(3)
        expect(result).to all(be_a(ExchangeRate))

        usd_rate = result.find { |r| r.source.code == 'USD' }
        expect(usd_rate.rate).to eq(BigDecimal('23.456'))
        expect(usd_rate.destination.code).to eq('CZK')
      end
    end

    context 'when currency codes have space or invalid' do
      let(:currency_codes) { ' USD , EUR , GBP,INVALID<>1 ' }
      it 'should drop the invalid ones and return rates for the valid ones' do
        result = service.call(currency_codes_input: currency_codes)
        expect(result.size).to eq(3)
        expect(result.map { |r| r.source.code }).to contain_exactly('USD', 'EUR', 'GBP')
      end
    end

    context 'when currency codes contains duplicate items' do
      let(:currency_codes) { ' USD , USD , USD ' }
      it 'should calculate the rates only once for the duplicates' do
        result = service.call(currency_codes_input: currency_codes)
        expect(result.size).to eq(1)
        expect(result.map { |r| r.source.code }).to contain_exactly('USD')
      end
    end

    context 'when a rate for the currency code is not provided by the provider' do
      let(:currency_codes) { 'USD,JPY' }
      it 'should drop the one that is not exist and return the rates only for the available currencies' do
        result = service.call(currency_codes_input: currency_codes)
        expect(result.size).to eq(1)
        expect(result.first.source.code).to eq('USD')
      end
    end

    context 'when the currency codes is empty or nil' do
      let(:currency_codes) { '' }
      it 'should returns an empty array and the provider never be called' do
        result = service.call(currency_codes_input: currency_codes)
        expect(result).to eq([])
        result = service.call(currency_codes_input: nil)
        expect(result).to eq([])
        expect(provider).not_to have_received(:fetch_rates)
      end
    end

    context 'when the provider returns nil' do
      before do
        allow(provider).to receive(:fetch_rates).and_return(nil)
      end
      it 'should return an empty array' do
        result = service.call(currency_codes_input: 'USD')
        expect(result).to eq([])
      end
    end

    context 'when the provider response doesnt contain the required attributes' do
      it 'should return an empty array if validFor is missed' do
        allow(provider).to receive(:fetch_rates).and_return(rates: { 'USD' => 1.22 })
        result = service.call(currency_codes_input: 'USD')
        expect(result).to eq([])
      end
      it 'should return an empty array if the validFor has invalid type' do
        allow(provider).to receive(:fetch_rates).and_return(validFor: '12345', rates: { 'USD' => 1.22 })
        result = service.call(currency_codes_input: 'USD')
        expect(result).to eq([])
      end
      it 'should return an empty array if rates is missed or empty' do
        allow(provider).to receive(:fetch_rates).and_return(validFor: Date.new(2025, 12, 19))
        result = service.call(currency_codes_input: 'USD')
        expect(result).to eq([])
      end
    end

    context 'when the provider raise an error' do
      it 'should return an empty array' do
        allow(provider).to receive(:fetch_rates).and_raise(StandardError, 'Network error')
        result = service.call(currency_codes_input: 'USD')
        expect(result).to eq([])
      end
    end
  end

end

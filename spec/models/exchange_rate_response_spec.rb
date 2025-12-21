# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ExchangeRateResponse do
  let(:source_currency) { Currency.new(code: 'USD') }
  let(:destination_currency) { Currency.new(code: 'CZK') }
  let(:exchange_rate) do
    ExchangeRate.new(
      source: source_currency,
      destination: destination_currency,
      rate: BigDecimal('23.456')
    )
  end
  let(:rates) { [exchange_rate] }

  describe 'validation' do
    context 'when rates is valid' do
      it 'should create an instance' do

        expect(described_class.new(rates: rates)).to be_a(described_class)
      end
    end

    context 'when rates is nil' do
      it 'should raise an error' do
        expect {
          described_class.new(rates: nil)
        }.to raise_error(ExchangeRateErrors::InvalidParameterError, 'rates is required')
      end
    end

    context 'when rates has invalid type' do
      it 'should raise an error' do
        expect {
          described_class.new(rates: 'not an array')
        }.to raise_error(ExchangeRateErrors::InvalidParameterError, 'rates needs to be an array')
      end
    end
  end

  describe 'serialization' do
    let(:response) { described_class.new(rates: rates) }

    context 'when rates is valid' do
      it 'serialize to json' do
        json = response.as_json

        expect(json).to be_a(Hash)
        expect(json).to have_key(:rates)
        expect(json[:rates]).to be_an(Array)
        expect(json[:rates].size).to eq(1)
        expect(json[:rates].first[:source]).to eq('USD')
        expect(json[:rates].first[:destination]).to eq('CZK')
        expect(json[:rates].first[:rate]).to eq('23.456')
        expect(json[:rates].first[:rate]).to be_a(String)
      end

      it 'serialize to json string' do
        json_string = response.to_json
        parsed = JSON.parse(json_string)

        expect(parsed).to have_key('rates')
      end
    end

    context 'when rates is an empty array' do
      let(:rates) { [] }
      it 'returns empty rates array' do
        json = response.as_json

        expect(json[:rates]).to eq([])
      end
    end

  end
end

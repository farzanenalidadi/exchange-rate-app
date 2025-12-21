# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ExchangeRate, type: :model do
  describe 'exchange validator' do

    context 'when params are valid'  do
      it 'should pass validation' do
        exchange = described_class.new(
          source: Currency.new(code: 'CZK'),
          destination: Currency.new(code: 'USD'),
          rate: '1.2'
        )

        expect(exchange).to be_valid
      end
    end


    context 'when params are nil' do
      it 'is invalid' do
        exchange = described_class.new(
          source: nil,
          destination: nil,
          rate: nil
        )

        expect(exchange).to be_invalid
        expect(exchange.errors).to include(:source, :destination, :rate)
      end
    end

    context 'when source is invalid' do
      it 'is invalid' do
        invalid_source = 'USD'
        exchange = described_class.new(
          source: invalid_source,
          destination: Currency.new(code: 'USD'),
          rate: '1.2'
        )

        expect(exchange).to be_invalid
        expect(exchange.errors[:source]).to be_present
      end
    end

    context 'when destination is invalid' do
      it 'is invalid' do
        invalid_destination = 'EUR'
        exchange = described_class.new(
          source: Currency.new(code: 'CZK'),
          destination: invalid_destination,
          rate: '1.2'
        )

        exchange.validate

        expect(exchange).to be_invalid
        expect(exchange.errors[:destination]).to be_present
      end
    end

    context 'when rate is invalid' do
      it 'is invalid' do
        invalid_rate = 'invalid' # Non-numeric string
        exchange = described_class.new(
          source: Currency.new(code: 'CZK'),
          destination: Currency.new(code: 'USD'),
          rate: invalid_rate
        )

        exchange.validate

        expect(exchange).to be_invalid
        expect(exchange.errors[:rate]).to be_present
      end
    end
  end

  describe '#equality and #hash' do
    it 'exchanges with same parameters are equal' do
      first_exchange = described_class.new(
        source: Currency.new(code: 'CZK'),
        destination: Currency.new(code: 'USD'),
        rate: '1.2'
      )
      second_exchange = described_class.new(
        source: Currency.new(code: 'czk'),
        destination: Currency.new(code: 'USD'),
        rate: '1.2'
      )

      expect(first_exchange).to eq(second_exchange)
      expect(first_exchange).to eql(second_exchange)
    end

    it 'exchanges with different parameters are unequal' do
      first_exchange = described_class.new(
        source: Currency.new(code: 'CZK'),
        destination: Currency.new(code: 'USD'),
        rate: '1.2'
      )
      other_exchange = described_class.new(
        source: Currency.new(code: 'CZK'),
        destination: Currency.new(code: 'USD'),
        rate: 3.5
      )

      expect(other_exchange).not_to eq(first_exchange)
      expect(other_exchange.eql?(first_exchange)).to be false
    end

    it 'hash works correctly with Set' do
      require 'set'

      first_exchange = described_class.new(
        source: Currency.new(code: 'CZK'),
        destination: Currency.new(code: 'USD'),
        rate: '1.2'
      )
      second_exchange = described_class.new(
        source: Currency.new(code: 'CZK'),
        destination: Currency.new(code: 'USD'),
        rate: '1.2'
      )
      other_exchange = described_class.new(
        source: Currency.new(code: 'CZK'),
        destination: Currency.new(code: 'USD'),
        rate: 3.5
      )

      set = Set.new([ first_exchange, second_exchange, other_exchange ])

      expect(set.size).to eq(2)
    end
  end
end

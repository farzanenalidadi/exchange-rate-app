# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Currency, type: :model do
  describe '#initialize' do
    it 'converts code to uppercase' do
      currency = described_class.new(code: 'usd')

      expect(currency.code).to eq('USD')
    end

    it 'code is immutable' do
      currency = described_class.new(code: 'usd')

      expect { currency.code = 'EUR' }.to raise_error(NoMethodError)
    end
  end

  describe 'currency validator' do
    context 'with valid code' do
      it 'is valid' do
        currency = described_class.new(code: 'eur')

        expect(currency.valid?).to be true
      end
    end

    context 'with nil or empty code' do
      it 'is invalid' do
        currency = described_class.new(code: nil)

        expect(currency.valid?).to be false
        expect(currency.errors[:code]).to be_present


        currency = described_class.new(code: "")

        expect(currency.valid?).to be false
        expect(currency.errors[:code]).to be_present
      end
    end

    context 'with incorrect code' do
      it 'is invalid' do
        currency = described_class.new(code: 'EU1')

        expect(currency.valid?).to be false
        expect(currency.errors[:code]).to be_present


        currency = described_class.new(code: 'dummy')

        expect(currency.valid?).to be false
        expect(currency.errors[:code]).to be_present
      end
    end
  end

  describe '#equality and #hash' do
    it 'currencies with the same code are equal' do
      first_currency = described_class.new(code: 'usd')
      second_currency = described_class.new(code: 'USD')

      expect(first_currency).to eq(second_currency)
      expect(first_currency.eql?(second_currency)).to be true
    end

    it 'currencies with different codes are unequal' do
      first_currency = described_class.new(code: 'usd')
      third_currency = described_class.new(code: 'eur')

      expect(first_currency).not_to eq(third_currency)
      expect(first_currency.eql?(third_currency)).to be false
    end

    it 'hash works correctly' do
      require 'set'

      first_currency = described_class.new(code: 'usd')
      second_currency = described_class.new(code: 'USD')
      third_currency = described_class.new(code: 'eur')

      set = Set.new([ first_currency, second_currency, third_currency ])

      expect(set.size).to eq(2)
    end
  end
end

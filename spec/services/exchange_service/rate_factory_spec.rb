# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ExchangeService::RateFactory do
  before do
    described_class.reset!
    allow(Rails.configuration).to receive(:exchange_rate_service).and_return('FakeRateService')
    allow(Rails.configuration).to receive(:exchange_rate_fallback_service).and_return('FallbackRateService')
    allow(ExchangeService::Provider::ProviderFactory).to receive(:build).and_return(FakeProvider.new("http://provider.com"))
  end

  describe 'build' do
    context 'when a valid configuration is set' do
      it 'should create a singleton rate service instance' do
        service = described_class.build
        expect(service).to equal(described_class.build)
        expect(service).to be_a(FakeRateService)
      end
    end

    context 'when the configuration is invalid' do
      before do
        allow(Rails.configuration).to receive(:exchange_rate_service).and_return("InvalidService")
      end
      it 'should return a singleton instance of the fallback service' do
        service = described_class.build
        expect(service).to equal(described_class.build)
        expect(service).to be_a(FallbackRateService)
      end
    end

  end

end

# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ExchangeService::Provider::ProviderFactory do
  before do
    allow(Rails.configuration).to receive(:exchange_rate_provider_url).and_return("http://fake-api.example.com")
    allow(Rails.configuration).to receive(:exchange_rate_provider).and_return("FakeProvider")
    described_class.reset!
  end


  describe 'build' do
    context 'when a valid rails configuration is set' do
      it 'should creates a provider instance' do
        provider = described_class.build
        expect(provider).to be_a(FakeProvider)
        expect(Rails.configuration).to have_received(:exchange_rate_provider_url).once
      end

      it 'should creates a singleton instance' do
        provider = described_class.build
        expect(provider).to equal(described_class.build)
      end
    end

    context 'when a provider configuration is invalid' do
      before do
        allow(Rails.configuration).to receive(:exchange_rate_provider).and_return("InvalidProvider")
      end
      it 'should return a singleton instance of the fallback provider' do
        provider = described_class.build
        expect(provider).to equal(described_class.build)
        expect(provider).to be_a(ExchangeService::Provider::FallbackProvider)
      end
    end

    context 'when a provider url configuration is invalid' do
      before do
        allow(Rails.configuration).to receive(:exchange_rate_provider_url).and_return("InvalidUrl")
      end
      it 'should return a singleton instance of the fallback provider' do
        provider = described_class.build
        expect(provider).to equal(described_class.build)
        expect(provider).to be_a(ExchangeService::Provider::FallbackProvider)
      end
    end

  end
end

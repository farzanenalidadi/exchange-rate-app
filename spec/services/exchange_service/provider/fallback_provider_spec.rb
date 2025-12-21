# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ExchangeService::Provider::FallbackProvider do
  subject(:provider) { described_class.new }

  describe 'fetch response' do
    let(:result) { provider.fetch_rates }

    it 'returns a hash' do
      expect(result).to eq(ExchangeService::Provider::BaseProvider::FALLBACK_RESPONSE)
    end

  end
end

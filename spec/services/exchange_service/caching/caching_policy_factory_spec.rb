# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ExchangeService::Caching::CachingPolicyFactory do
  before do
    stub_const("TestPolicy", Class.new(Caching::Policy) do
      def initialize(options); end

      def cacheable?
        false
      end

      def cache_key
        ""
      end

      def expires_in
        0
      end
    end)
  end

  describe 'build' do
    around do |example|
      policy = Rails.configuration.caching_policy
      Rails.configuration.caching_policy = "TestPolicy"
      example.run
    ensure
      Rails.configuration.caching_policy = policy
    end

    let(:valid_for) { Date.new(2025, 12, 19) }

    it 'creates a caching policy instance based on the given configuration' do
      policy = described_class.build(valid_for)
      expect(policy).to be_a(Caching::Policy)
      expect(policy).to be_a(TestPolicy)
    end
  end
end

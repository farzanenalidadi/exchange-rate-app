# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ExchangeService::Caching::CnbCachingPolicy do


  let(:prague_tz) { "Europe/Prague" }
  let(:publish_hour) { 14 }
  let(:publish_min) { 30 }

  subject(:policy) { described_class.new(valid_for) }

  describe 'validation' do
    context 'when params are valid' do
      let(:valid_for) { Date.new(2025, 1, 10) }
      it 'should create a policy instance with the given params' do
        expect(policy).to be_a(described_class)
      end
    end

    context 'when params are invalid' do
      let(:valid_for) { 12345 }
      it 'should create a policy that indicates that the data is not cacheable' do
        expect(policy).to be_a(described_class)
        expect(policy.cacheable?).to be false
      end
    end
  end

  describe 'cacheable data' do
    context 'when the given date is equal to the current time' do
      let(:valid_for) { Date.current }
      it 'should return true' do
        expect(policy.cacheable?).to be true
      end
    end
    context 'when the given date is bigger than the current time' do
      let(:valid_for) { Date.current + 2.day }
      it 'should return true' do
        expect(policy.cacheable?).to be true
      end
    end
  end

  describe 'cache key' do
    context 'when a date is given' do
      let(:valid_for) { Date.new(2025, 12, 19) }

      it 'should create a cache key with iso8601 formatted value of the given date' do
        expect(policy.cache_key).to eq('exchange_rates:cnb:2025-12-19')
      end
    end
  end

  describe 'calculate expiration time' do
    context 'when the data is cacheable' do
      around do |example|
        travel_to Time.zone.parse('2025-12-19 14:35:00').in_time_zone(prague_tz) do
          example.run
        end
      end

      let(:valid_for) { Date.current }

      it 'should return time until next publishing time' do
        next_refresh_time = valid_for.next_day
                                     .to_time
                                     .change(hour: publish_hour, min: publish_min)
        expected_seconds = next_refresh_time - Time.current
        expect(policy.expires_in).to eq(expected_seconds)
      end
    end

    context 'when data is not cacheable' do
      let(:valid_for) { Date.current - 1.day }
      it 'should set ttl to 5 minutes' do
        expect(policy.expires_in).to eq(5.minutes)
      end
    end

  end
end

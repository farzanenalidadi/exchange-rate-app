# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Factories::Base do

  class TestFactory < Factories::Base

    def self.create_instance!
      'test'
    end

    def self.create_fallback_instance!
      'fallback'
    end

  end

  before do
    TestFactory.reset!
  end

  describe 'build' do
    context 'when an instance creation request could be completed successfully' do
      it 'should create a new singleton instance' do
        allow(TestFactory).to receive(:create_instance!).and_call_original
        allow(TestFactory).to receive(:create_fallback_instance!).and_call_original
        first_instance = TestFactory.build
        second_instance = TestFactory.build
        expect(first_instance).to eq('test')
        expect(second_instance).to eq('test')
        expect(first_instance).to eq(second_instance)
        expect(TestFactory).to have_received(:create_instance!).exactly(:once)
        expect(TestFactory).not_to have_received(:create_fallback_instance!)
      end
    end

    context 'when an error is raised while creating an instance' do
      it 'should create a new singleton instance using fallback method' do
        allow(TestFactory).to receive(:create_instance!).and_raise(StandardError)
        allow(TestFactory).to receive(:create_fallback_instance!).and_call_original
        first_instance = TestFactory.build
        second_instance = TestFactory.build
        expect(first_instance).to eq('fallback')
        expect(second_instance).to eq('fallback')
        expect(first_instance).to eq(second_instance)
        expect(TestFactory).to have_received(:create_instance!).exactly(:once)
        expect(TestFactory).to have_received(:create_fallback_instance!).exactly(:once)
      end
    end

    context 'when multiple threads call the build method' do
      it 'should create a singleton instance without any race condition' do
        allow(TestFactory).to receive(:create_instance!).and_call_original
        threads = 10.times.map do
          Thread.new { TestFactory.build }
        end
        threads.each(&:join)
        results = threads.map(&:value)

        expect(results.uniq.size).to eq(1)
        expect(TestFactory).to have_received(:create_instance!).once
      end
    end
  end

  describe 'fallback instance' do
    context 'when fallback instance creation is requested' do
      it 'should return a new fallback instance using fallback method' do
        allow(TestFactory).to receive(:create_fallback_instance!).and_call_original
        allow(TestFactory).to receive(:create_instance!).and_call_original
        results = 10.times.map do
          TestFactory.build_fallback_instance!
        end
        expect(results.size).to eq(10)
        expect(results.uniq.size).to eq(1)
        expect(results[0]).to eq('fallback')
        expect(TestFactory).to have_received(:create_fallback_instance!).exactly(10).times
        expect(TestFactory).not_to have_received(:create_instance!)
      end
    end
  end

  describe 'reset the instance variable' do
    before do
      TestFactory.build
    end
    context 'when a singleton instance has been already created' do
      it 'should set the instance to nil' do
        allow(TestFactory).to receive(:create_instance!).and_call_original
        TestFactory.build
        TestFactory.reset!
        10.times.each do |i|
          TestFactory.build
        end
        expect(TestFactory).to have_received(:create_instance!).once
      end
    end
  end

  describe 'failure' do
    before do
      allow(TestFactory).to receive(:create_instance!).and_raise(StandardError, 'primary failed')
      allow(TestFactory).to receive(:create_fallback_instance!).and_raise(StandardError, 'fallback failed')
    end

    context 'when both instance creation and fallback creation logic fail' do
      it 'should raises the last error' do
        expect { TestFactory.build }.to raise_error(StandardError, 'fallback failed')
      end
    end
  end

end

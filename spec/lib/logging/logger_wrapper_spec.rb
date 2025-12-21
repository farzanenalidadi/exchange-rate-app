# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Logging::LoggerWrapper do
  let(:mock_logger) { instance_double(ActiveSupport::Logger) }

  before do
    allow(Rails).to receive(:logger).and_return(mock_logger)
    allow(mock_logger).to receive(:info)
    allow(mock_logger).to receive(:debug)
    allow(mock_logger).to receive(:warn)
    allow(mock_logger).to receive(:error)
  end

  describe 'logging' do
    it 'should log in the specified severity level' do
      described_class.info('test message')
      described_class.debug('test message')
      described_class.warn('test message')
      described_class.error('test message')
      expect(mock_logger).to have_received(:info).with('test message').once
      expect(mock_logger).to have_received(:debug).with('test message').once
      expect(mock_logger).to have_received(:warn).with('test message').once
      expect(mock_logger).to have_received(:error).with('test message').once
    end

    it 'should log message with context' do
      described_class.info('test message', key: 'value')
      expect(mock_logger).to have_received(:info).with('test message | key=value').once
    end


    it 'should log only context when no message is provided' do
      described_class.info(key: 'value')
      described_class.info(nil, key: 'value')
      described_class.info('', key: 'value')

      expect(mock_logger).to have_received(:info).with('key=value').exactly(3).times
    end

  end

  describe 'formatting' do

    context 'when the context has a hash value' do
      it 'should format it into json string' do
        described_class.info('test', data: { key: 'value', count: 42 })
        expect(mock_logger).to have_received(:info).with('test | data={"key":"value","count":42}')
      end
    end

    context 'when the context has an array value' do
      it 'should format the elements into a string that is joined with ,' do
        described_class.info('test', data: [1,2,3])
        expect(mock_logger).to have_received(:info).with('test | data=1,2,3')
      end
    end
  end

end

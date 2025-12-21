# frozen_string_literal: true

require 'rails_helper'

RSpec.describe HttpUrlValidator do
  describe "validation" do

    context "when url is valid" do
      it "should pass the checks and return a correct URI" do
        expect(described_class.validate!("http://127.0.0.1")).to be_a(URI::HTTP)
        expect(described_class.validate!("https://127.0.0.1")).to be_a(URI::HTTPS)
        expect(described_class.validate!("https://127.0.0.1:9090")).to be_a(URI::HTTPS)
      end
    end

    context "when url is invalid" do
      it "should raise an error" do
        expect { described_class.validate!("some invalid url input") }.to raise_error(ExchangeRateErrors::InvalidParameterError)
      end
    end

    context "when url has invalid protocol" do
      it "should raise an error" do
        expect { described_class.validate!("ftp://127.0.0.1") }.to raise_error(ExchangeRateErrors::InvalidParameterError)
      end
    end

    context "when url has no hostname" do
      it "should raise an error" do
        expect { described_class.validate!("http://:8080") }.to raise_error(ExchangeRateErrors::InvalidParameterError)
      end
    end

    context "when url is nil or empty" do
      it "should raise an error" do
        expect { described_class.validate!("") }.to raise_error(ExchangeRateErrors::InvalidParameterError)
        expect { described_class.validate!(nil) }.to raise_error(ExchangeRateErrors::InvalidParameterError)
        expect { described_class.validate!("some random text") }.to raise_error(ExchangeRateErrors::InvalidParameterError)
      end
    end

  end
end

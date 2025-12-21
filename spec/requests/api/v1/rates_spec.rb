require 'rails_helper'
require 'swagger_helper'

RSpec.describe "Api::V1::ExchangeRates", type: :request do

  describe "GET /index" do
    path "/api/v1/rates" do
      get "Returns exchange rates for given currencies" do
        tags "ExchangeRates"
        produces "application/json"
        parameter name: :currencies, in: :query, type: :string, description: "Comma-separated list of currency codes", required: true

        response "200", "exchange rates returned" do
          let(:currencies) { "USD,EUR" }
          run_test! do |response|
            data = JSON.parse(response.body)
            expect(data.is_a?(Hash)).to be(true)
            expect(data.key?("rates")).to be(true)
            expect(data["rates"][0]).to have_key("source")
            expect(data["rates"][0]).to have_key("destination")
            expect(data["rates"][0]).to have_key("rate")
          end
        end

      end
    end
  end

end

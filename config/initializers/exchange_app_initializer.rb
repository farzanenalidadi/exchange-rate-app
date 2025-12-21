
Rails.application.reloader.to_prepare do
  ExchangeService::Provider::ProviderFactory.reset!
end

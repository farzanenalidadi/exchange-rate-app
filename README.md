## Overview

This application serves as a currency exchange rate API that converts various currencies to Czech Koruna (CZK).

---

## Core Components

### Models

#### Currency (`app/models/currency.rb`)

Represents a currency with its ISO 4217 code.

**Usage Example:**
```ruby
currency = Currency.new(code: "usd")
currency.code
Currency.czk 
```

#### ExchangeRate (`app/models/exchange_rate.rb`)

Represents an exchange rate between two currencies.

#### ExchangeRateResponse (`app/models/exchange_rate_response.rb`)

Serializes exchange rates for API responses.

**JSON Structure:**
```json
{
  "rates": [
    {
      "source": "USD",
      "destination": "CZK",
      "rate": "23.456"
    }
  ]
}
```

---

### Services

The service layer implements the core business logic for fetching and processing exchange rates.

#### BaseRateService (`app/services/exchange_service/base_rate_service.rb`)

The foundation for all rate services, containing common logic. It catches all errors and returns empty array on any unhandled exception happens (fail-safe behavior)


#### RateService (`app/services/exchange_service/rate_service.rb`)

A simple implementation for `BaseRateService` that fetches rates directly from the provider without caching.


#### BaseCacheableRateService (`app/services/exchange_service/base_cacheable_rate_service.rb`)

Implements caching logic with multiple fallback levels for the `BaseRateService`.

**Cache Strategy:**
The service maintains two cache pointers:
1. **Latest Pointer**: Points to the most recent cacheable data
2. **Stale Pointer**: Points to the most recent data (even if outdated)

#### CacheableRateService (`app/services/exchange_service/cacheable_rate_service.rb`)

Concrete implementation that delegates caching policy decisions to `CachingPolicyFactory`.

#### RateFactory (`app/services/exchange_service/rate_factory.rb`)

Factory for creating rate services with automatic fallback.

**Configuration-Driven:**
```ruby
config.exchange_rate_service = "ExchangeService::CacheableRateService"
config.exchange_rate_fallback_service = "ExchangeService::RateService"
```

---

### Providers

Providers are responsible for fetching exchange rate data from external sources.

#### BaseProvider (`app/services/exchange_service/provider/base_provider.rb`)

Abstract base class for all providers.

#### CnbProvider (`app/services/exchange_service/provider/cnb_provider.rb`)

Fetches exchange rates from the Czech National Bank API.

#### FallbackProvider (`app/services/exchange_service/provider/fallback_provider.rb`)

A safety-net provider that returns an empty response.

**Purpose:**
- Used when primary provider creation fails
- Prevents application crashes
- Returns empty rates with a date 10 years in the past (signals stale data)

#### ProviderFactory (`app/services/exchange_service/provider/provider_factory.rb`)

Factory for creating provider instances with automatic fallback.

**Configuration:**
```ruby
config.exchange_rate_provider = "ExchangeService::Provider::CnbProvider"
config.exchange_rate_provider_url = "http://api.cnb.cz/cnbapi/exrates/daily?lang=EN"
config.exchange_rate_fallback_provider = "ExchangeService::Provider::FallbackProvider"
```

---

### Caching Policies

#### Caching::Policy (`app/lib/caching/policy.rb`)

Abstract base class defining the caching policy interface.

**Required Methods:**
- `expires_in`: How long until cache expires
- `cache_key`: Unique key for this cached data
- `cacheable?`: Whether data should be cached as "current"

#### CnbCachingPolicy (`app/services/exchange_service/caching/cnb_caching_policy.rb`)

Implements CNB-specific caching logic based on their publishing schedule.

**CNB Publishing Schedule:**
- New rates published daily at **14:30 Prague time**
- Rates are valid for the current business day

**Logic:**

1. **Cacheable Check:**
   - If `valid_for` date >= today → cacheable (current)
   - If `valid_for` date < today → not cacheable (stale)

2. **Cache Key:**
   - Format: `exchange_rates:cnb:2025-12-19`
   - Based on the `valid_for` date in ISO 8601 format

3. **Expiration Time:**
   - **If cacheable**: Expires at next publishing time (tomorrow 14:30 Prague time)
   - **If not cacheable**: Expires in 5 minutes (short-lived stale data)

**Why This Works:**
- Fresh data cached until new rates are expected
- Stale data cached briefly to handle temporary provider outages
- Time zone aware (Prague time) to match CNB's schedule

#### CachingPolicyFactory (`app/services/exchange_service/caching/caching_policy_factory.rb`)

Factory for creating caching policy instances.

---


## API Endpoints

### GET /api/v1/rates

Fetches exchange rates for specified currencies.

**Parameters:**
- `currencies` (required): Comma-separated list of currency codes

**Example Request:**
```bash
GET /api/v1/rates?currencies=USD,EUR,GBP
```

**Example Response:**
```json
{
  "rates": [
    {
      "source": "USD",
      "destination": "CZK",
      "rate": "23.456"
    },
    {
      "source": "EUR",
      "destination": "CZK",
      "rate": "25.789"
    },
    {
      "source": "GBP",
      "destination": "CZK",
      "rate": "29.123"
    }
  ]
}
```
---

## Setup and Installation

### Installation Steps

1. **Clone the repository:**
   ```bash
   git clone https://github.com/farzanenalidadi/exchange-rate-app.git
   cd exchange-rate-app
   ```

2. **Install dependencies:**
   ```bash
   bundle install
   ```

3. **Start the Rails server:**
   ```bash
   bin/rails server
   ```

4. **Access the application:**
   - API: `http://localhost:3000/api/v1/rates?currencies=USD,EUR`
   - Swagger UI: `http://localhost:3000/api-docs`

---

## Running Tests

The application uses RSpec for testing with comprehensive coverage.

### Run All Tests
```bash
bundle exec rspec
```

## Docker Support

### Dockerfile
The application includes Docker support for containerized deployment.

### Build Docker Image
```bash
docker build -t exchange-rate-app .
```

### Run Docker Container
```bash
docker run -e SECRET_KEY_BASE=$(rails secret)  -p 3000:3000 exchange-rate-app
```

---

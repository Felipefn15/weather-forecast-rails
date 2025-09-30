# Services Directory

This directory contains service objects that encapsulate business logic and external API interactions.

## Service Objects

### ZipCodeExtractor
- **Purpose**: Extracts zip codes from address strings
- **Usage**: `ZipCodeExtractor.extract(address)`
- **Returns**: String zip code or nil if not found

### WeatherApiService
- **Purpose**: Handles all weather API interactions
- **Usage**: `WeatherApiService.fetch_weather_data(zip_code)`
- **Features**:
  - Fetches current weather and forecast data
  - Handles demo mode when API key is not available
  - Formats API responses into consistent structure
  - Includes error handling for API failures

### WeatherCacheService
- **Purpose**: Manages weather data caching
- **Usage**: 
  - `WeatherCacheService.get(zip_code)` - retrieve cached data
  - `WeatherCacheService.set(zip_code, data)` - cache data
- **Features**:
  - 30-minute cache duration
  - Simple key-based caching using Rails.cache

## Design Principles

- **Single Responsibility**: Each service has one clear purpose
- **Stateless**: Services don't maintain state between calls
- **Testable**: Easy to unit test in isolation
- **Reusable**: Can be used across different parts of the application

# Facades Directory

This directory contains facade objects that provide a simplified interface to complex subsystems.

## Facade Objects

### WeatherFacade
- **Purpose**: Orchestrates weather-related operations using multiple services
- **Usage**: `WeatherFacade.get_forecast(address)`
- **Features**:
  - Validates input address
  - Extracts zip code using ZipCodeExtractor
  - Checks cache using WeatherCacheService
  - Fetches fresh data using WeatherApiService when needed
  - Returns consistent response format

## Design Principles

- **Simplified Interface**: Provides a single entry point for complex operations
- **Orchestration**: Coordinates multiple services to complete a business operation
- **Error Handling**: Centralizes error handling and validation
- **Consistent Response**: Returns standardized response format regardless of data source

class WeatherFacade
  def self.get_forecast(address)
    new(address).get_forecast
  end

  def initialize(address)
    @address = address
  end

  def get_forecast
    return validation_error if invalid_address?

    zip_code = extract_zip_code
    return zip_code_error if zip_code.nil?

    cached_forecast = get_cached_forecast(zip_code)
    return cached_forecast if cached_forecast

    fetch_and_cache_forecast(zip_code)
  end

  private

  def invalid_address?
    @address.nil? || @address.strip.empty?
  end

  def validation_error
    { error: "Please enter an address" }
  end

  def extract_zip_code
    ZipCodeExtractor.extract(@address)
  end

  def zip_code_error
    { error: "Could not extract zip code from address. Please include a valid zip code." }
  end

  def get_cached_forecast(zip_code)
    cached_data = WeatherCacheService.get(zip_code)
    return nil unless cached_data

    {
      forecast: cached_data,
      from_cache: true,
      zip_code: zip_code
    }
  end

  def fetch_and_cache_forecast(zip_code)
    weather_data = WeatherApiService.fetch_weather_data(zip_code)
    
    return { error: "Could not fetch weather data for the provided address" } if weather_data.nil?

    WeatherCacheService.set(zip_code, weather_data)
    
    {
      forecast: weather_data,
      from_cache: false,
      zip_code: zip_code
    }
  end
end

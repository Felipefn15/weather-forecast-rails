require 'test_helper'

class WeatherFacadeTest < ActiveSupport::TestCase
  def setup
    Rails.cache.clear
    @original_api_key = ENV['OPENWEATHER_API_KEY']
    ENV['OPENWEATHER_API_KEY'] = 'demo_key'
  end

  def teardown
    ENV['OPENWEATHER_API_KEY'] = @original_api_key
    Rails.cache.clear
  end

  test "returns error for nil address" do
    result = WeatherFacade.get_forecast(nil)
    
    assert_includes result.keys, :error
    assert_equal "Please enter an address", result[:error]
  end

  test "returns error for empty address" do
    result = WeatherFacade.get_forecast("")
    
    assert_includes result.keys, :error
    assert_equal "Please enter an address", result[:error]
  end

  test "returns error for address with only spaces" do
    result = WeatherFacade.get_forecast("   ")
    
    assert_includes result.keys, :error
    assert_equal "Please enter an address", result[:error]
  end

  test "returns error for address without zip code" do
    result = WeatherFacade.get_forecast("123 Main St, New York, NY")
    
    assert_includes result.keys, :error
    assert_equal "Could not extract zip code from address. Please include a valid zip code.", result[:error]
  end

  test "returns forecast data for valid address with zip code" do
    address = "123 Main St, New York, NY 10001"
    result = WeatherFacade.get_forecast(address)
    
    assert_not_includes result.keys, :error
    assert_includes result.keys, :forecast
    assert_includes result.keys, :from_cache
    assert_includes result.keys, :zip_code
    
    assert_equal "10001", result[:zip_code]
    assert_equal false, result[:from_cache]
    
    # Check forecast structure
    forecast = result[:forecast]
    assert_includes forecast.keys, :current
    assert_includes forecast.keys, :location
    assert_includes forecast.keys, :forecast
  end

  test "returns cached data when available" do
    address = "123 Main St, New York, NY 10001"
    zip_code = "10001"
    
    # Pre-populate cache
    cached_data = { current: { temperature: 72.5 }, location: { city: "New York" } }
    WeatherCacheService.set(zip_code, cached_data)
    
    result = WeatherFacade.get_forecast(address)
    
    assert_not_includes result.keys, :error
    assert_equal true, result[:from_cache]
    assert_equal cached_data, result[:forecast]
    assert_equal zip_code, result[:zip_code]
  end

  test "fetches fresh data when cache is empty" do
    address = "123 Main St, New York, NY 10001"
    zip_code = "10001"
    
    result = WeatherFacade.get_forecast(address)
    
    assert_not_includes result.keys, :error
    assert_equal false, result[:from_cache]
    assert_equal zip_code, result[:zip_code]
    
    # Verify data was cached
    cached_data = WeatherCacheService.get(zip_code)
    assert_not_nil cached_data
  end

  test "handles different zip codes correctly" do
    address_1 = "123 Main St, New York, NY 10001"
    address_2 = "456 Oak Ave, Los Angeles, CA 90210"
    
    result_1 = WeatherFacade.get_forecast(address_1)
    result_2 = WeatherFacade.get_forecast(address_2)
    
    assert_equal "10001", result_1[:zip_code]
    assert_equal "90210", result_2[:zip_code]
    
    # Verify different cache entries
    cached_1 = WeatherCacheService.get("10001")
    cached_2 = WeatherCacheService.get("90210")
    
    assert_not_nil cached_1
    assert_not_nil cached_2
    assert_not_equal cached_1, cached_2
  end

  test "returns error when API fails" do
    ENV['OPENWEATHER_API_KEY'] = 'invalid_key'
    
    # Mock WeatherApiService to return nil (simulating API failure)
    WeatherApiService.stub :fetch_weather_data, -> { nil } do
      address = "123 Main St, New York, NY 10001"
      result = WeatherFacade.get_forecast(address)
      
      assert_includes result.keys, :error
      assert_equal "Could not fetch weather data for the provided address", result[:error]
    end
  end

  test "extracts zip code correctly from various address formats" do
    test_cases = [
      ["123 Main St, New York, NY 10001", "10001"],
      ["10001 Main St, New York, NY", "10001"],
      ["Main St, New York, NY 10001", "10001"],
      ["123 Main St, New York, NY 10001, USA", "10001"]
    ]
    
    test_cases.each do |address, expected_zip|
      result = WeatherFacade.get_forecast(address)
      
      assert_not_includes result.keys, :error, "Failed for address: #{address}"
      assert_equal expected_zip, result[:zip_code], "Failed for address: #{address}"
    end
  end

  test "caches data after successful API call" do
    address = "123 Main St, New York, NY 10001"
    zip_code = "10001"
    
    # Clear cache first
    Rails.cache.clear
    
    result = WeatherFacade.get_forecast(address)
    
    # Verify data was cached
    cached_data = WeatherCacheService.get(zip_code)
    assert_not_nil cached_data
    assert_equal result[:forecast], cached_data
  end

  test "returns consistent response format" do
    address = "123 Main St, New York, NY 10001"
    result = WeatherFacade.get_forecast(address)
    
    # Check required keys are present
    required_keys = [:forecast, :from_cache, :zip_code]
    required_keys.each do |key|
      assert_includes result.keys, key, "Missing required key: #{key}"
    end
    
    # Check forecast structure
    forecast = result[:forecast]
    assert_includes forecast.keys, :current
    assert_includes forecast.keys, :location
    assert_includes forecast.keys, :forecast
  end
end

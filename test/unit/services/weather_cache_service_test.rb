require 'test_helper'

class WeatherCacheServiceTest < ActiveSupport::TestCase
  def setup
    Rails.cache.clear
  end

  test "sets and gets cached data" do
    zip_code = "10001"
    data = { temperature: 72.5, description: "sunny" }
    
    WeatherCacheService.set(zip_code, data)
    result = WeatherCacheService.get(zip_code)
    
    assert_equal data, result
  end

  test "returns nil for non-existent cache key" do
    zip_code = "99999"
    result = WeatherCacheService.get(zip_code)
    
    assert_nil result
  end

  test "exists? returns true for existing cache key" do
    zip_code = "10001"
    data = { temperature: 72.5 }
    
    WeatherCacheService.set(zip_code, data)
    
    assert WeatherCacheService.new(zip_code).exists?
  end

  test "exists? returns false for non-existent cache key" do
    zip_code = "99999"
    
    refute WeatherCacheService.new(zip_code).exists?
  end

  test "overwrites existing cache data" do
    zip_code = "10001"
    initial_data = { temperature: 72.5 }
    updated_data = { temperature: 75.0 }
    
    WeatherCacheService.set(zip_code, initial_data)
    WeatherCacheService.set(zip_code, updated_data)
    
    result = WeatherCacheService.get(zip_code)
    assert_equal updated_data, result
  end

  test "different zip codes have separate cache entries" do
    zip_code_1 = "10001"
    zip_code_2 = "10002"
    data_1 = { temperature: 72.5 }
    data_2 = { temperature: 75.0 }
    
    WeatherCacheService.set(zip_code_1, data_1)
    WeatherCacheService.set(zip_code_2, data_2)
    
    assert_equal data_1, WeatherCacheService.get(zip_code_1)
    assert_equal data_2, WeatherCacheService.get(zip_code_2)
  end

  test "cache key format is correct" do
    zip_code = "10001"
    expected_key = "weather_10001"
    
    WeatherCacheService.set(zip_code, {})
    
    # Access the private cache instance to verify key format
    cache_instance = Rails.cache
    assert cache_instance.exist?(expected_key)
  end
end

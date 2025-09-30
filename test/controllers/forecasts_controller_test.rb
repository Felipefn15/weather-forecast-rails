require 'test_helper'

class ForecastsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @original_api_key = ENV['OPENWEATHER_API_KEY']
    ENV['OPENWEATHER_API_KEY'] = 'demo_key'
    Rails.cache.clear
  end

  def teardown
    ENV['OPENWEATHER_API_KEY'] = @original_api_key
    Rails.cache.clear
  end

  test "should get index" do
    get forecasts_url
    assert_response :success
  end

  test "should show forecast for valid address" do
    get forecast_url, params: { address: "123 Main St, New York, NY 10001" }
    assert_response :success
    assert_template :show
    
    # Check instance variables are set
    assert_not_nil assigns(:forecast)
    assert_not_nil assigns(:from_cache)
    assert_not_nil assigns(:zip_code)
    assert_equal "10001", assigns(:zip_code)
  end

  test "should render index with error for empty address" do
    get forecast_url, params: { address: "" }
    assert_response :success
    assert_template :index
    assert_not_nil assigns(:error)
    assert_equal "Please enter an address", assigns(:error)
  end

  test "should render index with error for nil address" do
    get forecast_url, params: {}
    assert_response :success
    assert_template :index
    assert_not_nil assigns(:error)
    assert_equal "Please enter an address", assigns(:error)
  end

  test "should render index with error for address without zip code" do
    get forecast_url, params: { address: "123 Main St, New York, NY" }
    assert_response :success
    assert_template :index
    assert_not_nil assigns(:error)
    assert_equal "Could not extract zip code from address. Please include a valid zip code.", assigns(:error)
  end

  test "should render index with error for address with only spaces" do
    get forecast_url, params: { address: "   " }
    assert_response :success
    assert_template :index
    assert_not_nil assigns(:error)
    assert_equal "Please enter an address", assigns(:error)
  end

  test "should handle different zip codes" do
    test_cases = [
      "123 Main St, New York, NY 10001",
      "456 Oak Ave, Los Angeles, CA 90210",
      "789 Pine St, Chicago, IL 60601"
    ]
    
    test_cases.each do |address|
      get forecast_url, params: { address: address }
      assert_response :success
      assert_template :show
      assert_not_nil assigns(:forecast)
      assert_not_nil assigns(:zip_code)
    end
  end

  test "should use cached data when available" do
    zip_code = "10001"
    cached_data = { 
      current: { temperature: 72.5, description: "sunny" },
      location: { city: "New York", zip_code: zip_code }
    }
    
    # Pre-populate cache
    WeatherCacheService.set(zip_code, cached_data)
    
    get forecast_url, params: { address: "123 Main St, New York, NY 10001" }
    assert_response :success
    assert_template :show
    assert_equal true, assigns(:from_cache)
    assert_equal cached_data, assigns(:forecast)
  end

  test "should fetch fresh data when cache is empty" do
    zip_code = "10001"
    
    get forecast_url, params: { address: "123 Main St, New York, NY 10001" }
    assert_response :success
    assert_template :show
    assert_equal false, assigns(:from_cache)
    assert_not_nil assigns(:forecast)
    
    # Verify data was cached
    cached_data = WeatherCacheService.get(zip_code)
    assert_not_nil cached_data
  end

  test "should handle API errors gracefully" do
    ENV['OPENWEATHER_API_KEY'] = 'invalid_key'
    
    # Mock WeatherFacade to return error
    WeatherFacade.stub :get_forecast, -> { { error: "API Error" } } do
      get forecast_url, params: { address: "123 Main St, New York, NY 10001" }
      assert_response :success
      assert_template :index
      assert_not_nil assigns(:error)
      assert_equal "API Error", assigns(:error)
    end
  end

  test "should handle unexpected exceptions" do
    # Mock WeatherFacade to raise exception
    WeatherFacade.stub :get_forecast, -> { raise StandardError.new("Unexpected error") } do
      get forecast_url, params: { address: "123 Main St, New York, NY 10001" }
      assert_response :success
      assert_template :index
      assert_not_nil assigns(:error)
      assert_equal "An error occurred: Unexpected error", assigns(:error)
    end
  end

  test "should set correct instance variables for successful forecast" do
    get forecast_url, params: { address: "123 Main St, New York, NY 10001" }
    
    assert_response :success
    assert_template :show
    
    # Check forecast structure
    forecast = assigns(:forecast)
    assert_includes forecast.keys, :current
    assert_includes forecast.keys, :location
    assert_includes forecast.keys, :forecast
    
    # Check current weather data
    current = forecast[:current]
    assert_includes current.keys, :temperature
    assert_includes current.keys, :description
    assert_includes current.keys, :humidity
    assert_includes current.keys, :wind_speed
    assert_includes current.keys, :high
    assert_includes current.keys, :low
    
    # Check location data
    location = forecast[:location]
    assert_includes location.keys, :city
    assert_includes location.keys, :country
    assert_includes location.keys, :zip_code
    assert_equal "10001", location[:zip_code]
  end

  test "should handle multiple requests with same address" do
    address = "123 Main St, New York, NY 10001"
    
    # First request should fetch from API
    get forecast_url, params: { address: address }
    assert_response :success
    assert_template :show
    assert_equal false, assigns(:from_cache)
    
    # Second request should use cache
    get forecast_url, params: { address: address }
    assert_response :success
    assert_template :show
    assert_equal true, assigns(:from_cache)
  end

  test "should handle different address formats" do
    test_cases = [
      "123 Main St, New York, NY 10001",
      "10001 Main St, New York, NY",
      "Main St, New York, NY 10001",
      "123 Main St, New York, NY 10001, USA"
    ]
    
    test_cases.each do |address|
      get forecast_url, params: { address: address }
      assert_response :success
      assert_template :show
      assert_not_nil assigns(:forecast)
      assert_equal "10001", assigns(:zip_code)
    end
  end
end

require 'test_helper'

class WeatherApiServiceTest < ActiveSupport::TestCase
  def setup
    @zip_code = "10001"
    @original_api_key = ENV['OPENWEATHER_API_KEY']
  end

  def teardown
    ENV['OPENWEATHER_API_KEY'] = @original_api_key
  end

  test "returns demo data when using demo key" do
    ENV['OPENWEATHER_API_KEY'] = 'demo_key'
    
    result = WeatherApiService.fetch_weather_data(@zip_code)
    
    assert_not_nil result
    assert_includes result.keys, :current
    assert_includes result.keys, :location
    assert_includes result.keys, :forecast
    
    # Check current weather structure
    current = result[:current]
    assert_includes current.keys, :temperature
    assert_includes current.keys, :description
    assert_includes current.keys, :humidity
    assert_includes current.keys, :wind_speed
    assert_includes current.keys, :high
    assert_includes current.keys, :low
    
    # Check location structure
    location = result[:location]
    assert_includes location.keys, :city
    assert_includes location.keys, :country
    assert_includes location.keys, :zip_code
    assert_equal @zip_code, location[:zip_code]
    
    # Check forecast structure
    forecast = result[:forecast]
    assert_not_nil forecast
    assert forecast.is_a?(Array)
    assert_equal 5, forecast.length
    
    forecast.each do |day|
      assert_includes day.keys, :date
      assert_includes day.keys, :high
      assert_includes day.keys, :low
      assert_includes day.keys, :description
      assert_includes day.keys, :humidity
    end
  end

  test "demo data has realistic temperature values" do
    ENV['OPENWEATHER_API_KEY'] = 'demo_key'
    
    result = WeatherApiService.fetch_weather_data(@zip_code)
    current = result[:current]
    
    assert current[:temperature].is_a?(Numeric)
    assert current[:temperature] > 0
    assert current[:temperature] < 150 # Reasonable temperature range
    
    assert current[:high].is_a?(Numeric)
    assert current[:low].is_a?(Numeric)
    assert current[:high] >= current[:low]
  end

  test "demo data has valid humidity values" do
    ENV['OPENWEATHER_API_KEY'] = 'demo_key'
    
    result = WeatherApiService.fetch_weather_data(@zip_code)
    current = result[:current]
    
    assert current[:humidity].is_a?(Numeric)
    assert current[:humidity] >= 0
    assert current[:humidity] <= 100
  end

  test "demo data has valid wind speed values" do
    ENV['OPENWEATHER_API_KEY'] = 'demo_key'
    
    result = WeatherApiService.fetch_weather_data(@zip_code)
    current = result[:current]
    
    assert current[:wind_speed].is_a?(Numeric)
    assert current[:wind_speed] >= 0
  end

  test "demo data forecast has valid date format" do
    ENV['OPENWEATHER_API_KEY'] = 'demo_key'
    
    result = WeatherApiService.fetch_weather_data(@zip_code)
    forecast = result[:forecast]
    
    forecast.each do |day|
      date = day[:date]
      assert_match /\d{4}-\d{2}-\d{2}/, date
      
      # Verify it's a valid date
      parsed_date = Date.parse(date)
      assert parsed_date > Date.today
    end
  end

  test "demo data forecast has sequential dates" do
    ENV['OPENWEATHER_API_KEY'] = 'demo_key'
    
    result = WeatherApiService.fetch_weather_data(@zip_code)
    forecast = result[:forecast]
    
    dates = forecast.map { |day| Date.parse(day[:date]) }
    
    (1...dates.length).each do |i|
      assert_equal 1, (dates[i] - dates[i-1]).to_i
    end
  end

  test "handles different zip codes in demo mode" do
    ENV['OPENWEATHER_API_KEY'] = 'demo_key'
    
    different_zip = "90210"
    result = WeatherApiService.fetch_weather_data(different_zip)
    
    assert_equal different_zip, result[:location][:zip_code]
  end

  test "returns nil when API key is not demo and API fails" do
    ENV['OPENWEATHER_API_KEY'] = 'invalid_key'
    
    # Mock HTTParty to simulate API failure
    WeatherApiService.stub :get, -> { OpenStruct.new(success?: false) } do
      result = WeatherApiService.fetch_weather_data(@zip_code)
      assert_nil result
    end
  end

  test "formats current weather data correctly" do
    ENV['OPENWEATHER_API_KEY'] = 'demo_key'
    
    result = WeatherApiService.fetch_weather_data(@zip_code)
    current = result[:current]
    
    # Check that temperatures are rounded to 1 decimal place
    assert current[:temperature].is_a?(Float)
    assert_equal 1, current[:temperature].to_s.split('.').last.length
    
    assert current[:high].is_a?(Float)
    assert_equal 1, current[:high].to_s.split('.').last.length
    
    assert current[:low].is_a?(Float)
    assert_equal 1, current[:low].to_s.split('.').last.length
  end
end

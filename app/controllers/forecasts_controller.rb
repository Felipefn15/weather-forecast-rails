class ForecastsController < ApplicationController
  require 'httparty'
  require 'json'
  def index
    # Render the search form
  end

  def show
    address = params[:address]
    
    if address.nil? || address.strip.empty?
      @error = "Please enter an address"
      return render :index
    end

    begin
      # Extract zip code from address
      zip_code = extract_zip_code(address)
      
      if zip_code.nil?
        @error = "Could not extract zip code from address. Please include a valid zip code."
        return render :index
      end

      # Check cache first
      cache_key = "weather_#{zip_code}"
      cached_data = Rails.cache.read(cache_key)
      
      if cached_data
        @forecast = cached_data
        @from_cache = true
        @zip_code = zip_code
        return render :show
      end

      # Fetch weather data from API
      weather_data = fetch_weather_data(zip_code)
      
      if weather_data.nil?
        @error = "Could not fetch weather data for the provided address"
        return render :index
      end

      # Cache the data for 30 minutes
      Rails.cache.write(cache_key, weather_data, expires_in: 30.minutes)
      
      @forecast = weather_data
      @from_cache = false
      @zip_code = zip_code
      render :show

    rescue => e
      @error = "An error occurred: #{e.message}"
      render :index
    end
  end

  private

  def extract_zip_code(address)
    # Simple regex to extract 5-digit zip code
    zip_match = address.match(/\b\d{5}\b/)
    zip_match ? zip_match[0] : nil
  end

  def fetch_weather_data(zip_code)
    api_key = ENV['OPENWEATHER_API_KEY'] || 'demo_key'
    
    # If using demo key, return sample data
    if api_key == 'demo_key'
      return generate_demo_data(zip_code)
    end
    
    base_url = 'https://api.openweathermap.org/data/2.5'
    
    # Fetch current weather
    current_url = "#{base_url}/weather?zip=#{zip_code},US&appid=#{api_key}&units=imperial"
    current_response = HTTParty.get(current_url)
    
    return nil unless current_response.success?

    current_data = JSON.parse(current_response.body)
    
    # Fetch 5-day forecast
    forecast_url = "#{base_url}/forecast?zip=#{zip_code},US&appid=#{api_key}&units=imperial"
    forecast_response = HTTParty.get(forecast_url)
    
    forecast_data = nil
    if forecast_response.success?
      forecast_data = JSON.parse(forecast_response.body)
    end

    # Format the response
    {
      current: {
        temperature: current_data['main']['temp'].round(1),
        description: current_data['weather'][0]['description'],
        humidity: current_data['main']['humidity'],
        wind_speed: current_data['wind']['speed'],
        high: current_data['main']['temp_max'].round(1),
        low: current_data['main']['temp_min'].round(1)
      },
      location: {
        city: current_data['name'],
        country: current_data['sys']['country'],
        zip_code: zip_code
      },
      forecast: forecast_data ? format_forecast_data(forecast_data) : nil
    }
  end

  def generate_demo_data(zip_code)
    # Sample weather data for demonstration
    {
      current: {
        temperature: 72.5,
        description: "partly cloudy",
        humidity: 65,
        wind_speed: 8.2,
        high: 78.0,
        low: 68.0
      },
      location: {
        city: "New York",
        country: "US",
        zip_code: zip_code
      },
      forecast: [
        {
          date: (Date.today + 1).strftime('%Y-%m-%d'),
          high: 80.0,
          low: 70.0,
          description: "sunny",
          humidity: 60
        },
        {
          date: (Date.today + 2).strftime('%Y-%m-%d'),
          high: 75.0,
          low: 65.0,
          description: "cloudy",
          humidity: 70
        },
        {
          date: (Date.today + 3).strftime('%Y-%m-%d'),
          high: 82.0,
          low: 72.0,
          description: "partly cloudy",
          humidity: 55
        },
        {
          date: (Date.today + 4).strftime('%Y-%m-%d'),
          high: 77.0,
          low: 67.0,
          description: "rainy",
          humidity: 85
        },
        {
          date: (Date.today + 5).strftime('%Y-%m-%d'),
          high: 79.0,
          low: 69.0,
          description: "sunny",
          humidity: 50
        }
      ]
    }
  end

  def format_forecast_data(forecast_data)
    # Group forecast by day and get daily high/low
    daily_forecasts = {}
    
    forecast_data['list'].each do |item|
      date = Time.at(item['dt']).strftime('%Y-%m-%d')
      
      if daily_forecasts[date].nil?
        daily_forecasts[date] = {
          date: date,
          high: item['main']['temp_max'],
          low: item['main']['temp_min'],
          description: item['weather'][0]['description'],
          humidity: item['main']['humidity']
        }
      else
        daily_forecasts[date][:high] = [daily_forecasts[date][:high], item['main']['temp_max']].max
        daily_forecasts[date][:low] = [daily_forecasts[date][:low], item['main']['temp_min']].min
      end
    end

    # Convert to array and round temperatures
    daily_forecasts.values.map do |day|
      {
        date: day[:date],
        high: day[:high].round(1),
        low: day[:low].round(1),
        description: day[:description],
        humidity: day[:humidity]
      }
    end.first(5) # Return only next 5 days
  end
end

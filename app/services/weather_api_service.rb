class WeatherApiService
  include HTTParty
  
  def self.fetch_weather_data(zip_code)
    new(zip_code).fetch_weather_data
  end

  def initialize(zip_code)
    @zip_code = zip_code
    @api_key = ENV['OPENWEATHER_API_KEY'] || 'demo_key'
    @base_url = 'https://api.openweathermap.org/data/2.5'
  end

  def fetch_weather_data
    return generate_demo_data if @api_key == 'demo_key'
    
    current_data = fetch_current_weather
    return nil unless current_data

    forecast_data = fetch_forecast_data
    
    format_weather_response(current_data, forecast_data)
  end

  private

  def fetch_current_weather
    url = "#{@base_url}/weather?zip=#{@zip_code},US&appid=#{@api_key}&units=imperial"
    response = self.class.get(url)
    
    return nil unless response.success?
    JSON.parse(response.body)
  end

  def fetch_forecast_data
    url = "#{@base_url}/forecast?zip=#{@zip_code},US&appid=#{@api_key}&units=imperial"
    response = self.class.get(url)
    
    return nil unless response.success?
    JSON.parse(response.body)
  end

  def format_weather_response(current_data, forecast_data)
    {
      current: format_current_weather(current_data),
      location: format_location_data(current_data),
      forecast: forecast_data ? format_forecast_data(forecast_data) : nil
    }
  end

  def format_current_weather(data)
    {
      temperature: data['main']['temp'].round(1),
      description: data['weather'][0]['description'],
      humidity: data['main']['humidity'],
      wind_speed: data['wind']['speed'],
      high: data['main']['temp_max'].round(1),
      low: data['main']['temp_min'].round(1)
    }
  end

  def format_location_data(data)
    {
      city: data['name'],
      country: data['sys']['country'],
      zip_code: @zip_code
    }
  end

  def format_forecast_data(forecast_data)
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

    daily_forecasts.values.map do |day|
      {
        date: day[:date],
        high: day[:high].round(1),
        low: day[:low].round(1),
        description: day[:description],
        humidity: day[:humidity]
      }
    end.first(5)
  end

  def generate_demo_data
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
        zip_code: @zip_code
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
end

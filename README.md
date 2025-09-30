# Weather Forecast Application

A Ruby on Rails web application that provides weather forecasts for addresses with zip codes.

## Features

- **Address Input**: Accept addresses and automatically extract zip codes
- **Current Weather**: Display current temperature, description, humidity, and wind speed
- **High/Low Temperatures**: Show daily high and low temperatures
- **5-Day Forecast**: Extended weather forecast with daily predictions
- **30-Minute Caching**: Cache weather data for 30 minutes to improve performance
- **Cache Indicator**: Visual indicator when data is loaded from cache
- **Responsive Design**: Modern, mobile-friendly user interface
- **Error Handling**: Comprehensive validation and error messages

## Requirements

- Ruby 2.6.0 or higher
- Rails 6.1 or higher
- OpenWeatherMap API key (optional - demo data available)

## Setup

1. **Clone the repository**

   ```bash
   git clone <repository-url>
   cd weather_forecast
   ```

2. **Install dependencies**

   ```bash
   bundle install
   ```

3. **Set up environment variables**

   ```bash
   cp env.example .env
   ```

   Edit `.env` and add your OpenWeatherMap API key:

   ```
   OPENWEATHER_API_KEY=your_api_key_here
   ```

   Get a free API key at: <https://openweathermap.org/api>

4. **Create database**

   ```bash
   rails db:create
   ```

5. **Start the server**

   ```bash
   rails server
   ```

6. **Visit the application**
   Open your browser and go to `http://localhost:3000`

## Usage

1. Enter an address with a zip code (e.g., "123 Main St, New York, NY 10001")
2. Click "Get Weather Forecast"
3. View current weather conditions and 5-day forecast
4. Cache indicator shows when data is loaded from cache

## API Integration

The application integrates with OpenWeatherMap API:

- Current weather endpoint: `/weather`
- 5-day forecast endpoint: `/forecast`
- Supports both real API data and demo data

## Caching

- Weather data is cached for 30 minutes per zip code
- Uses Rails cache store (memory store in development)
- Cache indicator shows when data is served from cache
- Automatic cache expiration

## Demo Mode

If no API key is provided, the application runs in demo mode with sample weather data for testing purposes.

## Testing

Run the demo script to test functionality:

```bash
chmod +x demo.sh
./demo.sh
```

## Technical Details

### Framework

- **Ruby on Rails 6.1**: Web framework
- **HTTParty**: HTTP client for API calls
- **SQLite3**: Database (minimal usage for Rails structure)

### Architecture

- **MVC Pattern**: Controllers, Views, and Models
- **RESTful Routes**: Standard Rails routing
- **Action Controller**: Request handling
- **ERB Templates**: View rendering

### Caching Strategy

- **Rails Cache**: Built-in caching system
- **TTL**: 30-minute expiration
- **Key Strategy**: Based on zip code
- **Memory Store**: In-memory caching for development

## File Structure

```
weather_forecast/
├── app/
│   ├── controllers/
│   │   └── forecasts_controller.rb
│   └── views/
│       ├── layouts/
│       │   └── application.html.erb
│       └── forecasts/
│           ├── index.html.erb
│           └── show.html.erb
├── config/
│   ├── routes.rb
│   ├── application.rb
│   └── environments/
├── Gemfile
├── config.ru
├── env.example
└── README.md
```

## Requirements Met

✅ **Ruby on Rails**: Built with Rails 6.1 framework  
✅ **Address Input**: Accepts addresses with zip code extraction  
✅ **Current Temperature**: Displays current weather conditions  
✅ **High/Low Temperatures**: Shows daily temperature ranges  
✅ **Extended Forecast**: 5-day weather forecast  
✅ **30-Minute Caching**: Implements caching with TTL  
✅ **Cache Indicator**: Visual indicator for cached data  
✅ **Error Handling**: Comprehensive validation and error messages  

## Bonus Features

- Modern, responsive UI design
- Mobile-friendly interface
- Demo mode for testing without API key
- Comprehensive error handling
- Professional code structure
- Detailed documentation

## License

This project is open source and available under the [MIT License](LICENSE).

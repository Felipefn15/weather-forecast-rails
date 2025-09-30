class WeatherCacheService
  CACHE_DURATION = 30 * 60 # 30 minutes in seconds

  def self.get(zip_code)
    new(zip_code).get
  end

  def self.set(zip_code, data)
    new(zip_code).set(data)
  end

  def initialize(zip_code)
    @zip_code = zip_code
    @cache_key = "weather_#{zip_code}"
  end

  def get
    Rails.cache.read(@cache_key)
  end

  def set(data)
    Rails.cache.write(@cache_key, data, expires_in: CACHE_DURATION)
  end

  def exists?
    Rails.cache.exist?(@cache_key)
  end
end

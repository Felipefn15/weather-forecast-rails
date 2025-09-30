ENV['RAILS_ENV'] ||= 'test'
require_relative '../config/environment'
require 'rails/test_help'

class ActiveSupport::TestCase
  # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
  fixtures :all

  # Add more helper methods to be used by all tests here...
end

# Mock Rails.cache for testing
class MockCache
  def initialize
    @cache = {}
  end

  def read(key)
    @cache[key]
  end

  def write(key, value, options = {})
    @cache[key] = value
  end

  def exist?(key)
    @cache.key?(key)
  end

  def clear
    @cache.clear
  end
end

# Set up mock cache for testing
Rails.cache = MockCache.new

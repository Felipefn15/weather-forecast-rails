require 'test_helper'

class ZipCodeExtractorTest < ActiveSupport::TestCase
  test "extracts zip code from address with zip code" do
    address = "123 Main St, New York, NY 10001"
    result = ZipCodeExtractor.extract(address)
    assert_equal "10001", result
  end

  test "extracts zip code from address with zip code at beginning" do
    address = "10001 Main St, New York, NY"
    result = ZipCodeExtractor.extract(address)
    assert_equal "10001", result
  end

  test "extracts zip code from address with zip code at end" do
    address = "Main St, New York, NY 10001"
    result = ZipCodeExtractor.extract(address)
    assert_equal "10001", result
  end

  test "returns nil for address without zip code" do
    address = "123 Main St, New York, NY"
    result = ZipCodeExtractor.extract(address)
    assert_nil result
  end

  test "returns nil for empty address" do
    address = ""
    result = ZipCodeExtractor.extract(address)
    assert_nil result
  end

  test "returns nil for nil address" do
    address = nil
    result = ZipCodeExtractor.extract(address)
    assert_nil result
  end

  test "returns nil for address with only spaces" do
    address = "   "
    result = ZipCodeExtractor.extract(address)
    assert_nil result
  end

  test "extracts first zip code when multiple are present" do
    address = "123 Main St, New York, NY 10001, USA 10002"
    result = ZipCodeExtractor.extract(address)
    assert_equal "10001", result
  end

  test "does not extract zip codes that are not 5 digits" do
    address = "123 Main St, New York, NY 1234"
    result = ZipCodeExtractor.extract(address)
    assert_nil result
  end

  test "does not extract zip codes that are more than 5 digits" do
    address = "123 Main St, New York, NY 123456"
    result = ZipCodeExtractor.extract(address)
    assert_nil result
  end
end

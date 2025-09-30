class ZipCodeExtractor
  def self.extract(address)
    new(address).extract
  end

  def initialize(address)
    @address = address
  end

  def extract
    return nil if @address.nil? || @address.strip.empty?
    
    # Simple regex to extract 5-digit zip code
    zip_match = @address.match(/\b\d{5}\b/)
    zip_match ? zip_match[0] : nil
  end
end

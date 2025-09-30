class ForecastsController < ApplicationController
  def index
    # Render the search form
  end

  def show
    address = params[:address]
    
    begin
      result = WeatherFacade.get_forecast(address)
      
      if result[:error]
        @error = result[:error]
        render :index
      else
        @forecast = result[:forecast]
        @from_cache = result[:from_cache]
        @zip_code = result[:zip_code]
        render :show
      end

    rescue => e
      @error = "An error occurred: #{e.message}"
      render :index
    end
  end

end

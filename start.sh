#!/bin/bash

# Load environment variables if .env file exists
if [ -f .env ]; then
    export $(cat .env | grep -v '#' | awk '/=/ {print $1}')
fi

# Set default API key if not provided
if [ -z "$OPENWEATHER_API_KEY" ]; then
    echo "Warning: OPENWEATHER_API_KEY not set. Using demo key (limited functionality)"
    export OPENWEATHER_API_KEY="demo_key"
fi

# Start the application
bundle exec ruby app.rb

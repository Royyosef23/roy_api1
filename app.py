"""
Weather API Application for Learning DevOps with AKS
This application provides weather information and serves as a learning platform for:
- Docker containerization
- Kubernetes deployment on AKS
- GitOps workflows
- DevOps practices
"""
from flask import Flask, jsonify, request
from flask_cors import CORS
import requests
import os
import logging
import time
from datetime import datetime
import socket

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = Flask(__name__)
CORS(app)

# Configuration
OPENWEATHER_API_KEY = os.environ.get('OPENWEATHER_API_KEY', 'demo_key')
OPENWEATHER_BASE_URL = "http://api.openweathermap.org/data/2.5"

# Health check counter for monitoring
health_check_count = 0

@app.route('/health', methods=['GET'])
def health_check():
    """Health check endpoint for Kubernetes readiness/liveness probes"""
    global health_check_count
    health_check_count += 1
    
    health_data = {
        "status": "healthy",
        "timestamp": datetime.utcnow().isoformat(),
        "hostname": socket.gethostname(),
        "check_count": health_check_count,
        "version": "1.0.0"
    }
    
    logger.info(f"Health check #{health_check_count} from {socket.gethostname()}")
    return jsonify(health_data), 200

@app.route('/metrics', methods=['GET'])
def metrics():
    """Basic metrics endpoint for monitoring"""
    return jsonify({
        "health_checks": health_check_count,
        "hostname": socket.gethostname(),
        "uptime": time.time()
    }), 200

@app.route('/weather/<city>', methods=['GET'])
def get_weather(city):
    """Get current weather for a specific city"""
    try:
        # If no API key provided, return mock data for demo
        if OPENWEATHER_API_KEY == 'demo_key':
            mock_data = {
                "city": city,
                "temperature": 22,
                "description": "Partly cloudy",
                "humidity": 65,
                "wind_speed": 12,
                "source": "mock_data",
                "hostname": socket.gethostname(),
                "timestamp": datetime.utcnow().isoformat()
            }
            logger.info(f"Returning mock weather data for {city}")
            return jsonify(mock_data), 200
        
        # Real API call
        url = f"{OPENWEATHER_BASE_URL}/weather"
        params = {
            'q': city,
            'appid': OPENWEATHER_API_KEY,
            'units': 'metric'
        }
        
        response = requests.get(url, params=params, timeout=5)
        response.raise_for_status()
        
        data = response.json()
        
        weather_data = {
            "city": data['name'],
            "country": data['sys']['country'],
            "temperature": data['main']['temp'],
            "feels_like": data['main']['feels_like'],
            "description": data['weather'][0]['description'],
            "humidity": data['main']['humidity'],
            "pressure": data['main']['pressure'],
            "wind_speed": data['wind']['speed'],
            "visibility": data.get('visibility', 0) / 1000,  # Convert to km
            "source": "openweather_api",
            "hostname": socket.gethostname(),
            "timestamp": datetime.utcnow().isoformat()
        }
        
        logger.info(f"Weather data retrieved for {city}")
        return jsonify(weather_data), 200
        
    except requests.exceptions.RequestException as e:
        logger.error(f"API request failed: {str(e)}")
        return jsonify({"error": "Weather service unavailable", "hostname": socket.gethostname()}), 503
    except Exception as e:
        logger.error(f"Unexpected error: {str(e)}")
        return jsonify({"error": "Internal server error", "hostname": socket.gethostname()}), 500

@app.route('/weather', methods=['GET'])
def get_weather_by_query():
    """Get weather by query parameter"""
    city = request.args.get('city')
    if not city:
        return jsonify({"error": "City parameter is required"}), 400
    
    return get_weather(city)

@app.route('/forecast/<city>', methods=['GET'])
def get_forecast(city):
    """Get 5-day weather forecast for a city"""
    try:
        if OPENWEATHER_API_KEY == 'demo_key':
            mock_forecast = {
                "city": city,
                "forecast": [
                    {"date": "2025-08-05", "temp_min": 18, "temp_max": 25, "description": "Sunny"},
                    {"date": "2025-08-06", "temp_min": 20, "temp_max": 27, "description": "Partly cloudy"},
                    {"date": "2025-08-07", "temp_min": 19, "temp_max": 24, "description": "Rainy"},
                    {"date": "2025-08-08", "temp_min": 17, "temp_max": 22, "description": "Cloudy"},
                    {"date": "2025-08-09", "temp_min": 21, "temp_max": 28, "description": "Sunny"}
                ],
                "source": "mock_data",
                "hostname": socket.gethostname(),
                "timestamp": datetime.utcnow().isoformat()
            }
            return jsonify(mock_forecast), 200
        
        url = f"{OPENWEATHER_BASE_URL}/forecast"
        params = {
            'q': city,
            'appid': OPENWEATHER_API_KEY,
            'units': 'metric'
        }
        
        response = requests.get(url, params=params, timeout=5)
        response.raise_for_status()
        
        data = response.json()
        
        # Process forecast data (take one forecast per day)
        forecasts = []
        seen_dates = set()
        
        for item in data['list']:
            date = item['dt_txt'].split(' ')[0]
            if date not in seen_dates:
                forecasts.append({
                    "date": date,
                    "temp_min": item['main']['temp_min'],
                    "temp_max": item['main']['temp_max'],
                    "description": item['weather'][0]['description'],
                    "humidity": item['main']['humidity']
                })
                seen_dates.add(date)
                
            if len(forecasts) >= 5:
                break
        
        forecast_data = {
            "city": data['city']['name'],
            "country": data['city']['country'],
            "forecast": forecasts,
            "source": "openweather_api",
            "hostname": socket.gethostname(),
            "timestamp": datetime.utcnow().isoformat()
        }
        
        logger.info(f"Forecast data retrieved for {city}")
        return jsonify(forecast_data), 200
        
    except Exception as e:
        logger.error(f"Forecast error: {str(e)}")
        return jsonify({"error": "Forecast service unavailable", "hostname": socket.gethostname()}), 503

@app.route('/', methods=['GET'])
def root():
    """Root endpoint with API information"""
    api_info = {
        "service": "Weather API",
        "version": "1.0.0",
        "hostname": socket.gethostname(),
        "endpoints": {
            "health": "/health",
            "metrics": "/metrics",
            "current_weather": "/weather/<city> or /weather?city=<city>",
            "forecast": "/forecast/<city>"
        },
        "examples": {
            "current_weather": "/weather/London",
            "forecast": "/forecast/London"
        },
        "timestamp": datetime.utcnow().isoformat()
    }
    return jsonify(api_info), 200

if __name__ == '__main__':
    port = int(os.environ.get('PORT', 5000))
    debug_mode = os.environ.get('DEBUG', 'False').lower() == 'true'
    
    logger.info(f"Starting Weather API on port {port}")
    logger.info(f"Debug mode: {debug_mode}")
    logger.info(f"Hostname: {socket.gethostname()}")
    
    app.run(host='0.0.0.0', port=port, debug=debug_mode)

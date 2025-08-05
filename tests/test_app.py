import pytest
import json
from app import app

@pytest.fixture
def client():
    """Create a test client for the Flask application."""
    app.config['TESTING'] = True
    with app.test_client() as client:
        yield client

def test_health_check(client):
    """Test the health check endpoint."""
    response = client.get('/health')
    assert response.status_code == 200
    
    data = json.loads(response.data)
    assert data['status'] == 'healthy'
    assert 'timestamp' in data
    assert 'hostname' in data
    assert 'check_count' in data
    assert 'version' in data

def test_metrics_endpoint(client):
    """Test the metrics endpoint."""
    response = client.get('/metrics')
    assert response.status_code == 200
    
    data = json.loads(response.data)
    assert 'health_checks' in data
    assert 'hostname' in data
    assert 'uptime' in data

def test_root_endpoint(client):
    """Test the root endpoint."""
    response = client.get('/')
    assert response.status_code == 200
    
    data = json.loads(response.data)
    assert data['service'] == 'Weather API'
    assert data['version'] == '1.0.0'
    assert 'endpoints' in data
    assert 'examples' in data

def test_weather_endpoint_with_demo_key(client):
    """Test weather endpoint with demo key (mock data)."""
    response = client.get('/weather/London')
    assert response.status_code == 200
    
    data = json.loads(response.data)
    assert data['city'] == 'London'
    assert data['source'] == 'mock_data'
    assert 'temperature' in data
    assert 'description' in data
    assert 'hostname' in data

def test_weather_query_param(client):
    """Test weather endpoint with query parameter."""
    response = client.get('/weather?city=Paris')
    assert response.status_code == 200
    
    data = json.loads(response.data)
    assert data['city'] == 'Paris'
    assert data['source'] == 'mock_data'

def test_weather_missing_city(client):
    """Test weather endpoint without city parameter."""
    response = client.get('/weather')
    assert response.status_code == 400
    
    data = json.loads(response.data)
    assert 'error' in data
    assert data['error'] == 'City parameter is required'

def test_forecast_endpoint(client):
    """Test forecast endpoint with demo key (mock data)."""
    response = client.get('/forecast/Berlin')
    assert response.status_code == 200
    
    data = json.loads(response.data)
    assert data['city'] == 'Berlin'
    assert data['source'] == 'mock_data'
    assert 'forecast' in data
    assert len(data['forecast']) == 5
    
    # Check forecast structure
    for forecast in data['forecast']:
        assert 'date' in forecast
        assert 'temp_min' in forecast
        assert 'temp_max' in forecast
        assert 'description' in forecast

def test_multiple_health_checks(client):
    """Test that health check counter increments."""
    # First health check
    response1 = client.get('/health')
    data1 = json.loads(response1.data)
    count1 = data1['check_count']
    
    # Second health check
    response2 = client.get('/health')
    data2 = json.loads(response2.data)
    count2 = data2['check_count']
    
    assert count2 > count1

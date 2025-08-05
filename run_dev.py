#!/usr/bin/env python3
"""
Development server runner for Weather API
This script helps run the application locally for development
"""

import os
import sys
import subprocess
import time
from pathlib import Path

def check_python_version():
    """Check if Python version is compatible"""
    if sys.version_info < (3, 8):
        print("Python 3.8 or higher is required")
        sys.exit(1)
    print(f"Python {sys.version_info.major}.{sys.version_info.minor} detected")

def install_dependencies():
    """Install required dependencies"""
    print("Installing dependencies...")
    try:
        subprocess.check_call([sys.executable, "-m", "pip", "install", "-r", "requirements.txt"])
        print("Dependencies installed successfully")
    except subprocess.CalledProcessError:
        print("Failed to install dependencies")
        sys.exit(1)

def setup_environment():
    """Setup environment variables"""
    print("Setting up environment...")
    
    # Load .env file if exists
    env_file = Path(".env")
    if env_file.exists():
        print("Loading .env file")
        with open(env_file, 'r') as f:
            for line in f:
                if line.strip() and not line.startswith('#'):
                    key, value = line.strip().split('=', 1)
                    os.environ[key] = value
    
    # Set development defaults
    os.environ.setdefault('FLASK_ENV', 'development')
    os.environ.setdefault('DEBUG', 'true')
    os.environ.setdefault('PORT', '5000')
    os.environ.setdefault('OPENWEATHER_API_KEY', 'demo_key')
    
    print("Environment configured")

def run_tests():
    """Run tests if requested"""
    print("Running tests...")
    try:
        subprocess.check_call([sys.executable, "-m", "pytest", "tests/", "-v"])
        print("All tests passed")
        return True
    except subprocess.CalledProcessError:
        print("Some tests failed")
        return False
    except FileNotFoundError:
        print("pytest not found, installing...")
        subprocess.check_call([sys.executable, "-m", "pip", "install", "pytest", "pytest-cov"])
        return run_tests()

def start_server():
    """Start the Flask development server"""
    print("Starting Weather API server...")
    print(f"Server will be available at: http://localhost:{os.environ.get('PORT', '5000')}")
    print("API endpoints:")
    print("   - Health: /health")
    print("   - Weather: /weather/London")
    print("   - Forecast: /forecast/Paris")
    print("   - Metrics: /metrics")
    print("\n⏹️  Press Ctrl+C to stop the server\n")
    
    try:
        # Import and run the app
        from app import app
        port = int(os.environ.get('PORT', 5000))
        debug = os.environ.get('DEBUG', 'false').lower() == 'true'
        app.run(host='0.0.0.0', port=port, debug=debug)
    except KeyboardInterrupt:
        print("\nServer stopped")
    except ImportError as e:
        print(f"Failed to import app: {e}")
        print("Make sure all dependencies are installed")
        sys.exit(1)

def main():
    """Main function"""
    import argparse
    
    parser = argparse.ArgumentParser(description="Weather API Development Server")
    parser.add_argument("--test", action="store_true", help="Run tests before starting")
    parser.add_argument("--no-install", action="store_true", help="Skip dependency installation")
    parser.add_argument("--port", type=int, default=5000, help="Port to run on")
    
    args = parser.parse_args()
    
    print("Weather API Development Server")
    print("=" * 40)
    
    # Check Python version
    check_python_version()
    
    # Install dependencies
    if not args.no_install:
        install_dependencies()
    
    # Setup environment
    setup_environment()
    
    # Override port if specified
    if args.port != 5000:
        os.environ['PORT'] = str(args.port)
    
    # Run tests if requested
    if args.test:
        if not run_tests():
            choice = input("Tests failed. Continue anyway? (y/N): ")
            if choice.lower() != 'y':
                sys.exit(1)
    
    # Start server
    start_server()

if __name__ == "__main__":
    main()

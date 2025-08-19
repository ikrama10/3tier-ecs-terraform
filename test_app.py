#!/usr/bin/env python3
"""
Test script for 3-Tier ECS Application
Run this script after deployment to verify the application is working correctly.
"""

import requests
import json
import sys
import time

def test_health_endpoint(base_url):
    """Test the health check endpoint"""
    try:
        response = requests.get(f"{base_url}/health", timeout=10)
        if response.status_code == 200:
            data = response.json()
            print(f"✅ Health check passed: {data}")
            return True
        else:
            print(f"❌ Health check failed with status {response.status_code}")
            return False
    except requests.exceptions.RequestException as e:
        print(f"❌ Health check request failed: {e}")
        return False

def test_home_endpoint(base_url):
    """Test the home endpoint"""
    try:
        response = requests.get(base_url, timeout=10)
        if response.status_code == 200:
            data = response.json()
            print(f"✅ Home endpoint working: {data}")
            return True
        else:
            print(f"❌ Home endpoint failed with status {response.status_code}")
            return False
    except requests.exceptions.RequestException as e:
        print(f"❌ Home endpoint request failed: {e}")
        return False

def test_get_data_endpoint(base_url):
    """Test the GET /api/data endpoint"""
    try:
        response = requests.get(f"{base_url}/api/data", timeout=10)
        if response.status_code == 200:
            data = response.json()
            print(f"✅ GET data endpoint working: {data}")
            return True
        else:
            print(f"❌ GET data endpoint failed with status {response.status_code}")
            return False
    except requests.exceptions.RequestException as e:
        print(f"❌ GET data endpoint request failed: {e}")
            return False

def test_create_data_endpoint(base_url):
    """Test the POST /api/data endpoint"""
    test_data = {
        "name": "Test Item from Script",
        "description": "This is a test item created by the test script"
    }
    
    try:
        response = requests.post(
            f"{base_url}/api/data",
            json=test_data,
            headers={"Content-Type": "application/json"},
            timeout=10
        )
        if response.status_code == 201:
            data = response.json()
            print(f"✅ POST data endpoint working: {data}")
            return True
        else:
            print(f"❌ POST data endpoint failed with status {response.status_code}")
            print(f"Response: {response.text}")
            return False
    except requests.exceptions.RequestException as e:
        print(f"❌ POST data endpoint request failed: {e}")
        return False

def main():
    """Main test function"""
    if len(sys.argv) != 2:
        print("Usage: python test_app.py <base_url>")
        print("Example: python test_app.py http://your-alb-dns-name")
        sys.exit(1)
    
    base_url = sys.argv[1].rstrip('/')
    print(f"🧪 Testing 3-Tier ECS Application at: {base_url}")
    print("=" * 60)
    
    # Wait a bit for services to be ready
    print("⏳ Waiting 30 seconds for services to be ready...")
    time.sleep(30)
    
    tests = [
        ("Health Check", lambda: test_health_endpoint(base_url)),
        ("Home Endpoint", lambda: test_home_endpoint(base_url)),
        ("GET Data Endpoint", lambda: test_get_data_endpoint(base_url)),
        ("POST Data Endpoint", lambda: test_create_data_endpoint(base_url)),
    ]
    
    passed = 0
    total = len(tests)
    
    for test_name, test_func in tests:
        print(f"\n🔍 Testing: {test_name}")
        if test_func():
            passed += 1
        else:
            print(f"⚠️  {test_name} test failed")
    
    print("\n" + "=" * 60)
    print(f"📊 Test Results: {passed}/{total} tests passed")
    
    if passed == total:
        print("🎉 All tests passed! Your 3-tier application is working correctly.")
        print(f"🌐 You can now access your application at: {base_url}")
    else:
        print("❌ Some tests failed. Check the logs and ensure all services are running.")
        print("💡 Common issues:")
        print("   - ECS services not yet healthy")
        print("   - Database connection issues")
        print("   - Security group configuration problems")
        sys.exit(1)

if __name__ == "__main__":
    main()

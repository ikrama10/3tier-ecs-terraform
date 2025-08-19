from flask import Flask, jsonify, request
import requests
import os

app = Flask(__name__)

# Configuration
DB_CLIENT_SERVICE_URL = os.getenv('DB_CLIENT_SERVICE_URL', 'http://localhost:5001')

@app.route('/')
def home():
    return (
        """
        <!doctype html>
        <html lang="en">
        <head>
          <meta charset="utf-8" />
          <meta name="viewport" content="width=device-width, initial-scale=1" />
          <title>3-Tier ECS Application</title>
          <style>
            :root { color-scheme: light dark; }
            body { margin:0; font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, 'Noto Sans', 'Liberation Sans', sans-serif; background: #0f172a; color: #e2e8f0; }
            .wrap { min-height: 100vh; display:flex; align-items:center; justify-content:center; padding: 2rem; }
            .card { max-width: 780px; width: 100%; background: #111827; border: 1px solid #1f2937; border-radius: 16px; padding: 28px; box-shadow: 0 10px 25px rgba(0,0,0,.25); }
            h1 { margin: 0 0 8px; font-size: 28px; }
            p { margin: 6px 0; line-height: 1.6; color: #cbd5e1; }
            .badge { display:inline-block; padding: 4px 10px; border-radius: 999px; background: #1d4ed8; color: white; font-weight: 600; font-size: 12px; vertical-align: middle; }
            .muted { color: #94a3b8; }
            .grid { display:grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 12px; margin-top: 16px; }
            .tile { padding: 12px; background:#0b1220; border: 1px solid #1f2937; border-radius: 12px; }
            a { color: #60a5fa; text-decoration: none; }
            a:hover{ text-decoration: underline; }
          </style>
        </head>
        <body>
          <div class="wrap">
            <div class="card">
              <h1>Welcome to 3‑Tier ECS Application <span class="badge">Running</span></h1>
              <p class="muted">Tier: Frontend (Flask)</p>
              
          </div>
        </body>
        </html>
        """,
        200,
        {"Content-Type": "text/html; charset=utf-8"},
    )

@app.route('/health')
def health():
    return jsonify({"status": "healthy", "tier": "frontend"})

@app.route('/api/data', methods=['GET'])
def get_data():
    try:
        # Call db_client service to get data from database
        response = requests.get(f"{DB_CLIENT_SERVICE_URL}/api/data")
        return jsonify(response.json())
    except requests.exceptions.RequestException as e:
        return jsonify({"error": f"Failed to connect to db_client: {str(e)}"}), 500

@app.route('/api/data', methods=['POST'])
def create_data():
    try:
        data = request.get_json()
        # Call db_client service to create data in database
        response = requests.post(f"{DB_CLIENT_SERVICE_URL}/api/data", json=data)
        return jsonify(response.json()), response.status_code
    except requests.exceptions.RequestException as e:
        return jsonify({"error": f"Failed to connect to db_client: {str(e)}"}), 500

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=False)

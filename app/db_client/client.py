from flask import Flask, jsonify, request
import psycopg2
import os
import json
from datetime import datetime
import time

app = Flask(__name__)

# Database configuration
DB_CONFIG = {
    'host': os.getenv('DB_HOST', 'localhost'),
    'port': os.getenv('DB_PORT', '5432'),
    'database': os.getenv('DB_NAME', 'appdb'),
    'user': os.getenv('DB_USER', 'dbadmin'),
    'password': os.getenv('DB_PASSWORD', 'CHANGE_ME')
}

def get_db_connection():
    try:
        print(f"Attempting to connect to database: {DB_CONFIG['host']}:{DB_CONFIG['port']}")
        print(f"Database: {DB_CONFIG['database']}, User: {DB_CONFIG['user']}")
        
        conn = psycopg2.connect(**DB_CONFIG)
        print("Database connection successful!")
        return conn
    except psycopg2.Error as e:
        print(f"Error connecting to database: {e}")
        print(f"Error code: {e.pgcode}, Error message: {e.pgerror}")
        return None
    except Exception as e:
        print(f"Unexpected error connecting to database: {e}")
        return None

def test_db_connection():
    """Test database connection with retry logic"""
    max_retries = 3
    retry_delay = 5
    
    for attempt in range(max_retries):
        print(f"Database connection attempt {attempt + 1}/{max_retries}")
        
        conn = get_db_connection()
        if conn:
            try:
                cursor = conn.cursor()
                cursor.execute("SELECT version();")
                version = cursor.fetchone()
                print(f"Database version: {version[0]}")
                cursor.close()
                conn.close()
                return True
            except Exception as e:
                print(f"Error testing database connection: {e}")
                conn.close()
        
        if attempt < max_retries - 1:
            print(f"Retrying in {retry_delay} seconds...")
            time.sleep(retry_delay)
    
    return False

def init_database():
    """Initialize database with sample table"""
    print("Starting database initialization...")
    
    if not test_db_connection():
        print("Failed to establish database connection. Cannot initialize database.")
        return False
    
    conn = get_db_connection()
    if conn:
        try:
            cursor = conn.cursor()
            print("Creating sample_data table...")
            cursor.execute("""
                CREATE TABLE IF NOT EXISTS sample_data (
                    id SERIAL PRIMARY KEY,
                    name VARCHAR(100) NOT NULL,
                    description TEXT,
                    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
                )
            """)
            conn.commit()
            print("Table created successfully!")
            
            # Insert sample data if table is empty
            cursor.execute("SELECT COUNT(*) FROM sample_data")
            count = cursor.fetchone()[0]
            print(f"Current record count: {count}")
            
            if count == 0:
                print("Inserting sample data...")
                cursor.execute("""
                    INSERT INTO sample_data (name, description) VALUES 
                    ('Sample Item 1', 'This is a sample description'),
                    ('Sample Item 2', 'Another sample description')
                """)
                conn.commit()
                print("Database initialized with sample data")
            else:
                print("Database already contains data")
                
        except psycopg2.Error as e:
            print(f"Error initializing database: {e}")
            print(f"Error code: {e.pgcode}, Error message: {e.pgerror}")
            return False
        finally:
            conn.close()
    else:
        print("Could not connect to database for initialization")
        return False
    
    print("Database initialization completed successfully!")
    return True

# Initialize database when module is imported
print("=" * 50)
print("DB CLIENT STARTING UP")
print("=" * 50)
print(f"Environment variables:")
print(f"DB_HOST: {os.getenv('DB_HOST', 'NOT_SET')}")
print(f"DB_PORT: {os.getenv('DB_PORT', 'NOT_SET')}")
print(f"DB_NAME: {os.getenv('DB_NAME', 'NOT_SET')}")
print(f"DB_USER: {os.getenv('DB_USER', 'NOT_SET')}")
print(f"DB_PASSWORD: {'SET' if os.getenv('DB_PASSWORD') else 'NOT_SET'}")
print("=" * 50)

init_success = init_database()
if not init_success:
    print("WARNING: Database initialization failed! The service may not work properly.")

@app.route('/')
def home():
    return jsonify({
        "message": "Database Client Service",
        "tier": "Middle Tier (DB Client)",
        "status": "running",
        "db_initialized": init_success
    })

@app.route('/health')
def health():
    conn = get_db_connection()
    if conn:
        try:
            cursor = conn.cursor()
            cursor.execute("SELECT 1")
            cursor.fetchone()
            cursor.close()
            conn.close()
            return jsonify({
                "status": "healthy", 
                "tier": "db_client", 
                "database": "connected",
                "db_initialized": init_success
            })
        except Exception as e:
            conn.close()
            return jsonify({
                "status": "unhealthy", 
                "tier": "db_client", 
                "database": "error",
                "error": str(e),
                "db_initialized": init_success
            }), 500
    else:
        return jsonify({
            "status": "unhealthy", 
            "tier": "db_client", 
            "database": "disconnected",
            "db_initialized": init_success
        }), 500

@app.route('/api/data', methods=['GET'])
def get_data():
    if not init_success:
        return jsonify({"error": "Database not initialized"}), 500
    
    conn = get_db_connection()
    if not conn:
        return jsonify({"error": "Database connection failed"}), 500
    
    try:
        cursor = conn.cursor()
        cursor.execute("SELECT id, name, description, created_at FROM sample_data ORDER BY created_at DESC")
        rows = cursor.fetchall()
        
        data = []
        for row in rows:
            data.append({
                "id": row[0],
                "name": row[1],
                "description": row[2],
                "created_at": row[3].isoformat() if row[3] else None
            })
        
        return jsonify({"data": data, "count": len(data)})
        
    except psycopg2.Error as e:
        return jsonify({"error": f"Database error: {str(e)}"}), 500
    finally:
        conn.close()

@app.route('/api/data', methods=['POST'])
def create_data():
    if not init_success:
        return jsonify({"error": "Database not initialized"}), 500
    
    conn = get_db_connection()
    if not conn:
        return jsonify({"error": "Database connection failed"}), 500
    
    try:
        data = request.get_json()
        if not data or 'name' not in data:
            return jsonify({"error": "Name is required"}), 400
        
        cursor = conn.cursor()
        cursor.execute(
            "INSERT INTO sample_data (name, description) VALUES (%s, %s) RETURNING id",
            (data['name'], data.get('description', ''))
        )
        
        new_id = cursor.fetchone()[0]
        conn.commit()
        
        return jsonify({
            "message": "Data created successfully",
            "id": new_id,
            "name": data['name'],
            "description": data.get('description', '')
        }), 201
        
    except psycopg2.Error as e:
        return jsonify({"error": f"Database error: {str(e)}"}), 500
    finally:
        conn.close()

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5001, debug=False)

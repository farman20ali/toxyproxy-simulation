from flask import Flask, jsonify, request
import psycopg2
import os
import time
import logging
from datetime import datetime

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = Flask(__name__)

# Database configuration
DB_HOST = os.getenv("DB_HOST", "localhost")
DB_PORT = int(os.getenv("DB_PORT", 5432))
DB_USER = os.getenv("DB_USER", "postgres")
DB_PASSWORD = os.getenv("DB_PASSWORD", "admin123/?")
DB_NAME = os.getenv("DB_NAME", "postgres")

def get_db_connection():
    """Create a database connection with timeout"""
    try:
        conn = psycopg2.connect(
            host=DB_HOST,
            port=DB_PORT,
            user=DB_USER,
            password=DB_PASSWORD,
            dbname=DB_NAME,
            connect_timeout=5
        )
        return conn
    except Exception as e:
        logger.error(f"Database connection failed: {str(e)}")
        raise

@app.route("/health")
def health_check():
    """Simple health check endpoint"""
    return jsonify({
        "status": "healthy",
        "timestamp": datetime.now().isoformat(),
        "service": "chaos-api"
    })

@app.route("/ping-db")
def ping_db():
    """Test database connectivity through toxiproxy"""
    start_time = time.time()
    
    try:
        conn = get_db_connection()
        cur = conn.cursor()
        
        # Execute a simple query
        cur.execute("SELECT NOW(), version()")
        result = cur.fetchone()
        timestamp = result[0]
        version = result[1]
        
        cur.close()
        conn.close()
        
        response_time = (time.time() - start_time) * 1000  # Convert to milliseconds
        
        return jsonify({
            "status": "success",
            "database_time": str(timestamp),
            "database_version": version.split()[0:2],  # Just PostgreSQL version
            "response_time_ms": round(response_time, 2),
            "connection_details": {
                "host": DB_HOST,
                "port": DB_PORT,
                "database": DB_NAME
            }
        })
        
    except Exception as e:
        response_time = (time.time() - start_time) * 1000
        logger.error(f"Database ping failed: {str(e)}")
        
        return jsonify({
            "status": "error",
            "message": str(e),
            "response_time_ms": round(response_time, 2),
            "connection_details": {
                "host": DB_HOST,
                "port": DB_PORT,
                "database": DB_NAME
            }
        }), 500

@app.route("/stress-test")
def stress_test():
    """Perform multiple database operations to test under chaos conditions"""
    operations = int(request.args.get('operations', 5))
    start_time = time.time()
    results = []
    
    for i in range(operations):
        op_start = time.time()
        try:
            conn = get_db_connection()
            cur = conn.cursor()
            
            # Perform different types of queries
            queries = [
                "SELECT COUNT(*) FROM information_schema.tables",
                "SELECT current_timestamp",
                "SELECT pg_database_size(current_database())",
                "SELECT usename FROM pg_user LIMIT 1"
            ]
            
            query = queries[i % len(queries)]
            cur.execute(query)
            result = cur.fetchone()
            
            cur.close()
            conn.close()
            
            op_time = (time.time() - op_start) * 1000
            results.append({
                "operation": i + 1,
                "query": query,
                "result": str(result[0]) if result else None,
                "time_ms": round(op_time, 2),
                "status": "success"
            })
            
        except Exception as e:
            op_time = (time.time() - op_start) * 1000
            results.append({
                "operation": i + 1,
                "error": str(e),
                "time_ms": round(op_time, 2),
                "status": "failed"
            })
    
    total_time = (time.time() - start_time) * 1000
    success_count = sum(1 for r in results if r["status"] == "success")
    
    return jsonify({
        "total_operations": operations,
        "successful_operations": success_count,
        "failed_operations": operations - success_count,
        "total_time_ms": round(total_time, 2),
        "average_time_ms": round(total_time / operations, 2),
        "results": results
    })

@app.route("/connection-info")
def connection_info():
    """Get current connection configuration"""
    return jsonify({
        "database_config": {
            "host": DB_HOST,
            "port": DB_PORT,
            "user": DB_USER,
            "database": DB_NAME,
            "password_set": bool(DB_PASSWORD)
        },
        "environment": {
            "flask_env": os.getenv("FLASK_ENV", "production")
        }
    })

if __name__ == "__main__":
    logger.info(f"Starting Chaos API server...")
    logger.info(f"Database config: {DB_HOST}:{DB_PORT}/{DB_NAME}")
    app.run(host="0.0.0.0", port=5000, debug=True)

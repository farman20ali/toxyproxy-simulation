from flask import Flask, request, jsonify, make_response
import requests
import time
import os

app = Flask(__name__)

# Configuration
EXTERNAL_API_BASE = os.getenv("EXTERNAL_API_BASE", "https://api.example.com")

@app.route('/health')
def health():
    """Health check"""
    return jsonify({"status": "healthy", "service": "simple-proxy"})

@app.route('/', defaults={'path': ''}, methods=['GET', 'POST', 'PUT', 'DELETE', 'PATCH', 'OPTIONS', 'HEAD'])
@app.route('/<path:path>', methods=['GET', 'POST', 'PUT', 'DELETE', 'PATCH', 'OPTIONS', 'HEAD'])
def proxy_all(path):
    """
    Simple proxy - forwards ALL requests to external API
    Whatever path you send, it forwards to the external API
    """
    start_time = time.time()
    
    # Build the target URL
    target_url = f"{EXTERNAL_API_BASE}/{path}"
    if request.query_string:
        target_url += f"?{request.query_string.decode()}"
    
    # Debug info
    print(f"Proxying {request.method} {target_url}")
    print(f"Headers: {dict(request.headers)}")
    
    try:
        # Forward the request with same method, headers, and data
        response = requests.request(
            method=request.method,
            url=target_url,
            headers={key: value for key, value in request.headers if key != 'Host'},
            data=request.get_data(),
            params=request.args,
            timeout=30,
            allow_redirects=False,
            verify=False  # Disable SSL verification for testing
        )
        
        response_time = (time.time() - start_time) * 1000
        
        # Filter response headers to avoid conflicts
        safe_headers = {}
        for key, value in response.headers.items():
            # Skip headers that Flask should manage
            if key.lower() not in ['content-length', 'transfer-encoding', 'connection', 'server', 'content-encoding']:
                safe_headers[key] = value
        
        # Return the response with timing info in headers
        content = response.text
        
        flask_response = make_response(content, response.status_code)
        
        # Add only safe headers
        flask_response.headers['Content-Type'] = response.headers.get('Content-Type', 'application/json')
        flask_response.headers['Cache-Control'] = response.headers.get('Cache-Control', 'no-cache')
        
        # Add proxy info headers
        flask_response.headers['X-Proxy-Response-Time'] = f"{response_time:.2f}ms"
        flask_response.headers['X-Proxy-Target'] = target_url
        flask_response.headers['X-Proxy-Status'] = "success"
        
        return flask_response
        
    except Exception as e:
        response_time = (time.time() - start_time) * 1000
        
        return jsonify({
            "proxy_error": True,
            "error": str(e),
            "target_url": target_url,
            "response_time_ms": response_time
        }), 500

if __name__ == '__main__':
    print(f"Starting Simple Proxy Server...")
    print(f"Proxying to: {EXTERNAL_API_BASE}")
    app.run(host='0.0.0.0', port=8090, debug=True)

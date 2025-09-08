FROM python:3.11-slim

WORKDIR /app

# Install dependencies
RUN pip install flask requests

# Copy the proxy file
COPY simple-proxy.py .

# Expose port
EXPOSE 8090

# Run the proxy
CMD ["python", "simple-proxy.py"]

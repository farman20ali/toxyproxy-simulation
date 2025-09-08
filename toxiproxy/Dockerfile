FROM shopify/toxiproxy:latest

# Install additional tools
USER root
RUN apk add --no-cache curl bash

# Copy configuration script
COPY toxiproxy-config.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/toxiproxy-config.sh

# Expose ports
EXPOSE 8474 8666

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=10s --retries=3 \
    CMD curl -f http://localhost:8474/version || exit 1

# Start toxiproxy server
CMD ["toxiproxy-server"]

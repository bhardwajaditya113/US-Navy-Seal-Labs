#!/bin/bash
set -e

# Copy .env if needed
cp -n /home/site/wwwroot/.env.example /home/site/wwwroot/.env 2>/dev/null || true

# Start PHP-FPM in the foreground
exec php-fpm

#!/bin/bash
# Configure nginx for CodeIgniter
if [ -f /etc/nginx/sites-available/default ]; then
    # Add rewrite rules for CodeIgniter
    sed -i 's|try_files $uri $uri/ =404;|try_files $uri $uri/ /index.php?$query_string;|g' /etc/nginx/sites-available/default 2>/dev/null || true
fi
# Start PHP-FPM
exec /usr/sbin/php-fpm

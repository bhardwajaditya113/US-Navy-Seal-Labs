#!/bin/bash

# Laravel Azure deployment script
cd /home/site/wwwroot

# Install composer dependencies if not exists
if [ -f "composer.json" ] && [ ! -d "vendor" ]; then
    echo "Installing composer dependencies..."
    composer install --no-dev --optimize-autoloader --no-interaction
fi

# Create .env if it doesn't exist
if [ ! -f ".env" ]; then
    echo "Creating .env file..."
    cp .env.example .env 2>/dev/null || echo "APP_ENV=production" > .env
fi

# Generate app key if needed
if ! grep -q "APP_KEY=base64:" .env; then
    echo "Generating application key..."
    php artisan key:generate --force
fi

# Create symbolic link for storage
if [ ! -L "public/storage" ]; then
    php artisan storage:link 2>/dev/null || true
fi

# Set permissions
chmod -R 755 storage bootstrap/cache 2>/dev/null || true

echo "Laravel deployment complete!"

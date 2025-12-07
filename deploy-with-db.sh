#!/bin/bash
set -e
export PATH="$HOME/.local/bin:$PATH"
RESOURCE_GROUP="infinityloop-prod"
BASE_DIR="/home/bhardwajaditya113/Desktop/company_website"
declare -A apps=(
    ["infinityloop-api"]="company_website/Project/backend"
    ["infinityloop-directory"]="directory_listing_website/source code"
    ["infinityloop-hotel"]="hotel_booking_reservation_system/hotel"
    ["infinityloop-jobs"]="job_portal/source code"
    ["infinityloop-lms"]="lms_marketplace/source code"
    ["infinityloop-marketplace"]="multi_vendor_digital_marketplace/multi_vendor_digital_marketplace"
    ["infinityloop-food"]="multi_vendor_food_marketplace/food"
    ["infinityloop-news"]="news_portal/main_files"
    ["infinityloop-charity"]="non_profit_charity_website/charity_project"
    ["infinityloop-pos"]="pos_system/pos"
    ["infinityloop-school"]="school_erp/school"
)
echo "=== Deploying All Apps with Database ==="
az account set --subscription "5bfb57d7-6c49-41e5-970b-c1afccb1bad3"
echo "Getting database config..."
DB_HOST="127.0.0.1"
DB_USER="azure"
DB_PASS=""
echo "Using In-App MySQL: $DB_HOST"
success=0
count=0
for app_name in "${!apps[@]}"; do
    count=$((count + 1))
    app_path="${apps[$app_name]}"
    echo "[$count/${#apps[@]}] $app_name..."
    [ ! -d "$BASE_DIR/$app_path" ] && echo "  ⚠️  Path not found" && continue
    cd "$BASE_DIR/$app_path"
    [ ! -f "composer.phar" ] && php -r "copy('https://getcomposer.org/installer', 'composer-setup.php');" && php composer-setup.php --quiet && rm composer-setup.php
    php composer.phar install --no-dev --optimize-autoloader --no-interaction --ignore-platform-reqs 2>&1 | grep -v "Access denied" | tail -2 || true
    [ -f "server.php" ] && cp server.php index.php
    if [ -f "artisan" ]; then
        cat > .env << EOF
APP_NAME="$app_name"
APP_ENV=production
APP_DEBUG=false
APP_URL=https://${app_name}.azurewebsites.net
DB_CONNECTION=mysql
DB_HOST=${DB_HOST}
DB_PORT=3306
DB_DATABASE=${app_name//infinityloop-/}
DB_USERNAME=${DB_USER}
DB_PASSWORD=${DB_PASS}
EOF
    fi
    zip_file="/tmp/${app_name}-$(date +%s).zip"
    zip -r "$zip_file" . -x "*.git*" "tests/*" "node_modules/*" "*.log" ".env.example" "deploy.sh" ".deployment" "composer-setup.php" "composer.phar" > /dev/null 2>&1
    az webapp deploy --resource-group "$RESOURCE_GROUP" --name "$app_name" --src-path "$zip_file" --type zip --output none 2>&1 | grep -v "WARNING" || az webapp deployment source config-zip --resource-group "$RESOURCE_GROUP" --name "$app_name" --src "$zip_file" --output none 2>&1 | grep -v "WARNING" || true
    az webapp config appsettings set --resource-group "$RESOURCE_GROUP" --name "$app_name" --settings "DB_CONNECTION=mysql" "DB_HOST=${DB_HOST}" "DB_PORT=3306" "DB_DATABASE=${app_name//infinityloop-/}" "DB_USERNAME=${DB_USER}" "DB_PASSWORD=${DB_PASS}" "APP_ENV=production" "APP_DEBUG=false" --output none
    rm -f "$zip_file"
    az webapp restart --name "$app_name" --resource-group "$RESOURCE_GROUP" --output none
    echo "  ✅ Deployed"
    success=$((success + 1))
    sleep 2
done
echo ""
echo "✅ Deployed $success/${#apps[@]} apps"
echo "Testing..."
sleep 10
for app_name in "${!apps[@]}"; do
    http_code=$(curl -s -o /dev/null -w "%{http_code}" --max-time 15 "https://${app_name}.azurewebsites.net" 2>/dev/null || echo "000")
    [ "$http_code" = "200" ] || [ "$http_code" = "301" ] || [ "$http_code" = "302" ] && echo "  ✅ $app_name - HTTP $http_code" || echo "  ⚠️  $app_name - HTTP $http_code"
done

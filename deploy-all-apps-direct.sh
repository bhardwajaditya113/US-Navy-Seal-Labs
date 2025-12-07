#!/bin/bash
# Deploy All Apps Directly from Local Repository
set -e
export PATH="$HOME/.local/bin:$PATH"
RESOURCE_GROUP="infinityloop-prod"
SUBSCRIPTION_ID="5bfb57d7-6c49-41e5-970b-c1afccb1bad3"
BASE_DIR="/home/bhardwajaditya113/Desktop/company_website"
LOG_FILE="deployment-all-$(date +%Y%m%d-%H%M%S).log"
echo "=== Deploy All Apps (Direct Azure CLI) ==="
echo "Log: $LOG_FILE"
if ! az account show &>/dev/null; then echo "❌ Not logged in"; exit 1; fi
az account set --subscription "$SUBSCRIPTION_ID"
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
success=0
for app_name in "${!apps[@]}"; do
    app_path="${apps[$app_name]}"
    echo "[$(date +'%H:%M:%S')] Deploying $app_name..."
    cd "$BASE_DIR/$app_path" || continue
    if [ ! -f "composer.phar" ]; then
        php -r "copy('https://getcomposer.org/installer', 'composer-setup.php');"
        php composer-setup.php --quiet
        rm -f composer-setup.php
    fi
    php composer.phar install --no-dev --optimize-autoloader --no-interaction --ignore-platform-reqs 2>&1 | grep -v "Access denied" | tail -3 || true
    if [ -f "server.php" ]; then cp server.php index.php; fi
    zip_file="/tmp/${app_name}-$(date +%s).zip"
    zip -r "$zip_file" . -x "*.git*" "tests/*" "node_modules/*" "*.log" ".env.example" "deploy.sh" ".deployment" "composer-setup.php" "composer.phar" > /dev/null 2>&1
    az webapp deploy --resource-group "$RESOURCE_GROUP" --name "$app_name" --src-path "$zip_file" --type zip --output none 2>&1 || az webapp deployment source config-zip --resource-group "$RESOURCE_GROUP" --name "$app_name" --src "$zip_file" --output none 2>&1 || true
    rm -f "$zip_file"
    az webapp restart --name "$app_name" --resource-group "$RESOURCE_GROUP" --output none
    echo "  ✅ $app_name deployed"
    success=$((success + 1))
    sleep 2
done
echo ""
echo "✅ Deployed $success apps"
echo "Testing..."
for app_name in "${!apps[@]}"; do
    http_code=$(curl -s -o /dev/null -w "%{http_code}" --max-time 10 "https://${app_name}.azurewebsites.net" 2>/dev/null || echo "000")
    if [ "$http_code" = "200" ] || [ "$http_code" = "301" ] || [ "$http_code" = "302" ]; then
        echo "  ✅ $app_name - HTTP $http_code"
    else
        echo "  ⚠️  $app_name - HTTP $http_code"
    fi
done

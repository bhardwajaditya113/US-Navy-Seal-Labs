#!/bin/bash
export PATH="$HOME/.local/bin:$PATH"
RESOURCE_GROUP="infinityloop-prod"
BASE_DIR="/home/bhardwajaditya113/Desktop/company_website"
DB_HOST="127.0.0.1"
DB_USER="azure"
DB_PASS=""
declare -A apps=(["infinityloop-api"]="company_website/Project/backend:api_db" ["infinityloop-directory"]="directory_listing_website/source code:directory_db" ["infinityloop-hotel"]="hotel_booking_reservation_system/hotel:hotel_db" ["infinityloop-lms"]="lms_marketplace/source code:lms_db" ["infinityloop-marketplace"]="multi_vendor_digital_marketplace/multi_vendor_digital_marketplace:marketplace_db" ["infinityloop-food"]="multi_vendor_food_marketplace/food:food_db" ["infinityloop-school"]="school_erp/school:school_db")
for app_name in "${!apps[@]}"; do
    IFS=':' read -r app_path db_name <<< "${apps[$app_name]}"
    [ ! -d "$BASE_DIR/$app_path" ] && continue
    cd "$BASE_DIR/$app_path"
    zip_file="/tmp/${app_name}-fast.zip"
    zip -r "$zip_file" . -x "*.git*" "tests/*" "node_modules/*" "*.log" ".env.example" "deploy.sh" ".deployment" "vendor/*" > /dev/null 2>&1
    az webapp deploy --resource-group "$RESOURCE_GROUP" --name "$app_name" --src-path "$zip_file" --type zip --output none 2>&1 | grep -v "WARNING" || true
    az webapp config appsettings set --resource-group "$RESOURCE_GROUP" --name "$app_name" --settings "APP_ENV=production" "APP_DEBUG=false" "DB_CONNECTION=mysql" "DB_HOST=${DB_HOST}" "DB_PORT=3306" "DB_DATABASE=${db_name}" "DB_USERNAME=${DB_USER}" "DB_PASSWORD=${DB_PASS}" --output none 2>&1 || true
    rm -f "$zip_file"
    az webapp restart --name "$app_name" --resource-group "$RESOURCE_GROUP" --output none 2>&1 || true
    echo "✅ $app_name"
done
echo "✅ Fast deployment done!"

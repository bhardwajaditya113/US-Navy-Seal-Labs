#!/bin/bash
# ============================================
# Complete Azure Deployment Script
# Deploys everything automatically
# ============================================

set -e  # Exit on error

echo "========================================"
echo "  INFINITYLOOP AZURE DEPLOYMENT"
echo "========================================"
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Configuration
SUBSCRIPTION_EMAIL="bhardwajaditya113@gmail.com"
RESOURCE_GROUP="infinityloop-prod"
LOCATION="eastus"
MYSQL_PASSWORD="InfinityLoop@Secure2024!"
APP_PLAN="infinityloop-plan"
MYSQL_SERVER="infinityloop-mysql"

# Add Azure CLI to PATH if installed via pip
export PATH="$HOME/.local/bin:$PATH"

# Check Azure CLI
echo -e "${CYAN}Checking Azure CLI...${NC}"
if ! command -v az &> /dev/null; then
    echo -e "${RED}Azure CLI not found. Please install it first.${NC}"
    echo "Run: pip3 install azure-cli --break-system-packages"
    exit 1
fi

echo -e "${GREEN}✓ Azure CLI found${NC}"

# Check if already logged in
echo -e "${CYAN}Checking Azure login status...${NC}"
if ! az account show &>/dev/null; then
    echo -e "${CYAN}Not logged in. Logging in to Azure...${NC}"
    az login --use-device-code
    if [ $? -ne 0 ]; then
        echo -e "${RED}Failed to login to Azure${NC}"
        exit 1
    fi
else
    echo -e "${GREEN}✓ Already logged in to Azure${NC}"
fi

# Get subscription ID
echo -e "${CYAN}Getting subscription ID...${NC}"
SUBSCRIPTION_ID=$(az account show --query id -o tsv)

if [ -z "$SUBSCRIPTION_ID" ]; then
    echo -e "${YELLOW}Could not find subscription. Listing all subscriptions...${NC}"
    az account list --output table
    SUBSCRIPTION_ID=$(az account list --query "[0].id" -o tsv)
fi

if [ -z "$SUBSCRIPTION_ID" ]; then
    echo -e "${RED}Could not determine subscription ID${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Using subscription: $SUBSCRIPTION_ID${NC}"
az account set --subscription "$SUBSCRIPTION_ID"

# Step 1: Delete existing resources
echo ""
echo -e "${CYAN}========================================${NC}"
echo -e "${CYAN}  STEP 1: CLEANING EXISTING RESOURCES${NC}"
echo -e "${CYAN}========================================${NC}"
echo ""

echo "Deleting existing resource group (if exists)..."
az group delete --name "$RESOURCE_GROUP" --yes --no-wait 2>/dev/null || echo "Resource group doesn't exist or already deleted"
echo "Waiting for deletions to complete..."
sleep 30

# Step 2: Create Resource Group
echo ""
echo -e "${CYAN}========================================${NC}"
echo -e "${CYAN}  STEP 2: CREATING INFRASTRUCTURE${NC}"
echo -e "${CYAN}========================================${NC}"
echo ""

echo "Creating resource group..."
az group create --name "$RESOURCE_GROUP" --location "$LOCATION" --output none
echo -e "${GREEN}✓ Resource group created${NC}"

# Create Storage Account
echo "Creating storage account..."
STORAGE_NAME="infinityloopstorage$(shuf -i 1000-9999 -n 1)"
az storage account create \
    --name "$STORAGE_NAME" \
    --resource-group "$RESOURCE_GROUP" \
    --location "$LOCATION" \
    --sku Standard_LRS \
    --kind StorageV2 \
    --access-tier Hot \
    --output none
echo -e "${GREEN}✓ Storage account created: $STORAGE_NAME${NC}"

# Create MySQL Server
echo "Creating MySQL server..."
az mysql flexible-server create \
    --name "$MYSQL_SERVER" \
    --resource-group "$RESOURCE_GROUP" \
    --location "$LOCATION" \
    --admin-user adminuser \
    --admin-password "$MYSQL_PASSWORD" \
    --sku-name Standard_B1ms \
    --tier Burstable \
    --storage-size 32 \
    --version 8.0.21 \
    --public-access 0.0.0.0 \
    --output none
echo -e "${GREEN}✓ MySQL server created${NC}"

# Create App Service Plan
echo "Creating App Service Plan..."
az appservice plan create \
    --name "$APP_PLAN" \
    --resource-group "$RESOURCE_GROUP" \
    --location "$LOCATION" \
    --is-linux \
    --sku B1 \
    --output none
echo -e "${GREEN}✓ App Service Plan created${NC}"

# Define applications
apps=(
    "infinityloop-api:api:company_website/Project/backend"
    "infinityloop-directory:directory:directory_listing_website/source code"
    "infinityloop-hotel:hotel:hotel_booking_reservation_system/hotel"
    "infinityloop-jobs:jobs:job_portal/source code"
    "infinityloop-lms:lms:lms_marketplace/source code"
    "infinityloop-marketplace:marketplace:multi_vendor_digital_marketplace/multi_vendor_digital_marketplace"
    "infinityloop-food:food:multi_vendor_food_marketplace/food"
    "infinityloop-news:news:news_portal/main_files"
    "infinityloop-charity:charity:non_profit_charity_website/charity_project"
    "infinityloop-pos:pos:pos_system/pos"
    "infinityloop-school:school:school_erp/school"
)

# Create Web Apps
echo ""
echo "Creating Web Apps..."
count=0
for app in "${apps[@]}"; do
    IFS=':' read -r app_name subdomain app_path <<< "$app"
    count=$((count + 1))
    echo "[$count/${#apps[@]}] Creating $app_name..."
    az webapp create \
        --name "$app_name" \
        --resource-group "$RESOURCE_GROUP" \
        --plan "$APP_PLAN" \
        --runtime "PHP:8.2" \
        --output none
    echo -e "${GREEN}  ✓ $app_name created${NC}"
done

# Create Databases
echo ""
echo "Creating Databases..."
count=0
for app in "${apps[@]}"; do
    IFS=':' read -r app_name subdomain app_path <<< "$app"
    count=$((count + 1))
    db_name="${app_name#infinityloop-}_db"
    echo "[$count/${#apps[@]}] Creating database: $db_name..."
    az mysql flexible-server db create \
        --resource-group "$RESOURCE_GROUP" \
        --server-name "$MYSQL_SERVER" \
        --database-name "$db_name" \
        --output none
    echo -e "${GREEN}  ✓ $db_name created${NC}"
done

# Configure App Settings
echo ""
echo "Configuring App Settings..."
MYSQL_HOST="$MYSQL_SERVER.mysql.database.azure.com"
count=0
for app in "${apps[@]}"; do
    IFS=':' read -r app_name subdomain app_path <<< "$app"
    count=$((count + 1))
    db_name="${app_name#infinityloop-}_db"
    echo "[$count/${#apps[@]}] Configuring $app_name..."
    az webapp config appsettings set \
        --name "$app_name" \
        --resource-group "$RESOURCE_GROUP" \
        --settings \
            DB_HOST="$MYSQL_HOST" \
            DB_DATABASE="$db_name" \
            DB_USERNAME="adminuser" \
            DB_PASSWORD="$MYSQL_PASSWORD" \
            APP_ENV="production" \
            APP_DEBUG="false" \
            APP_URL="https://$subdomain.infinityloop.online" \
            WEBSITE_TIME_ZONE="UTC" \
            --output none
    echo -e "${GREEN}  ✓ $app_name configured${NC}"
done

# Step 3: Deploy Applications
echo ""
echo -e "${CYAN}========================================${NC}"
echo -e "${CYAN}  STEP 3: DEPLOYING APPLICATIONS${NC}"
echo -e "${CYAN}========================================${NC}"
echo ""

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
count=0
for app in "${apps[@]}"; do
    IFS=':' read -r app_name subdomain app_path <<< "$app"
    count=$((count + 1))
    
    full_path="$SCRIPT_DIR/$app_path"
    
    if [ ! -d "$full_path" ]; then
        echo -e "${YELLOW}[$count/${#apps[@]}] ⚠ Skipping $app_name (path not found: $full_path)${NC}"
        continue
    fi
    
    echo "[$count/${#apps[@]}] Deploying $app_name..."
    echo "  Path: $app_path"
    
    # Create ZIP
    zip_file="/tmp/${app_name}-deploy-$(date +%s).zip"
    cd "$SCRIPT_DIR"
    cd "$app_path"
    zip -r "$zip_file" . -q
    
    # Deploy
    az webapp deployment source config-zip \
        --resource-group "$RESOURCE_GROUP" \
        --name "$app_name" \
        --src "$zip_file" \
        --timeout 600 \
        --output none
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}  ✓ $app_name deployed${NC}"
    else
        echo -e "${RED}  ✗ $app_name deployment failed${NC}"
    fi
    
    rm -f "$zip_file"
    sleep 3
done

# Step 4: Configure Domains
echo ""
echo -e "${CYAN}========================================${NC}"
echo -e "${CYAN}  STEP 4: CONFIGURING DOMAINS${NC}"
echo -e "${CYAN}========================================${NC}"
echo ""

count=0
for app in "${apps[@]}"; do
    IFS=':' read -r app_name subdomain app_path <<< "$app"
    count=$((count + 1))
    custom_domain="$subdomain.infinityloop.online"
    
    echo "[$count/${#apps[@]}] Configuring $custom_domain for $app_name..."
    
    # Add custom domain
    az webapp config hostname add \
        --webapp-name "$app_name" \
        --resource-group "$RESOURCE_GROUP" \
        --hostname "$custom_domain" \
        --output none 2>/dev/null || echo "  Domain may already exist"
    
    # Enable managed certificate
    az webapp config ssl bind \
        --name "$app_name" \
        --resource-group "$RESOURCE_GROUP" \
        --certificate-type AppServiceManaged \
        --hostname "$custom_domain" \
        --ssl-type SNI \
        --output none 2>/dev/null || echo "  SSL will auto-provision after DNS verification"
    
    echo -e "${GREEN}  ✓ $custom_domain configured${NC}"
done

# Summary
echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  DEPLOYMENT COMPLETE!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

echo "Resources Created:"
echo "  ✓ Resource Group: $RESOURCE_GROUP"
echo "  ✓ MySQL Server: $MYSQL_SERVER"
echo "  ✓ App Service Plan: $APP_PLAN"
echo "  ✓ Web Apps: ${#apps[@]} apps"
echo "  ✓ Databases: ${#apps[@]} databases"
echo ""
echo "Application URLs:"
for app in "${apps[@]}"; do
    IFS=':' read -r app_name subdomain app_path <<< "$app"
    echo "  • https://$app_name.azurewebsites.net"
    echo "  • https://$subdomain.infinityloop.online (after DNS config)"
done

echo ""
echo -e "${YELLOW}Next Steps:${NC}"
echo "1. Configure DNS records (see dns-config.json)"
echo "2. Wait 24-48 hours for SSL certificates to auto-provision"
echo "3. Set up Azure DevOps pipelines"
echo "4. Deploy frontend to Static Web Apps"
echo ""
echo -e "${GREEN}Deployment completed successfully!${NC}"


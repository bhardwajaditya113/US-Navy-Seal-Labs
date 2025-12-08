# Install Azure CLI First

Before running the deployment, you need to install Azure CLI.

## Quick Install (Linux)

```bash
# Option 1: Using package manager (requires sudo)
curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash

# Option 2: Using pip (if you have pip)
pip3 install azure-cli --break-system-packages

# Option 3: Manual installation
curl -sL https://aka.ms/InstallAzureCLIDeb -o install.sh
chmod +x install.sh
sudo ./install.sh
```

## After Installation

```bash
# Verify installation
az --version

# Login
az login

# Verify subscription
az account show
```

## Then Run Deployment

```bash
./deploy-now.sh
```



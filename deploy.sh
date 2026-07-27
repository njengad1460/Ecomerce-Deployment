#!/bin/bash

# Deploy script for Ecomerce-Deployment infrastructure
# This script sets environment variables and runs Terraform

set -e  # Exit on any error

echo "🚀 Starting Terraform deployment..."

# Check if password variables are already set in environment
if [ -z "$TF_VAR_db_root_password" ] || [ -z "$TF_VAR_db_password" ]; then
    echo "❌ Database password environment variables not set!"
    echo ""
    echo "Please set the following environment variables before running this script:"
    echo "  export TF_VAR_db_root_password='your_root_password'"
    echo "  export TF_VAR_db_password='your_app_password'"
    echo ""
    echo "Then run this script again."
    exit 1
fi

echo "✅ Database passwords loaded from environment"
echo "📁 Changing to env directory..."

cd env

echo ""
echo "📋 Running Terraform plan..."
terraform plan

echo ""
echo "Do you want to apply these changes? (yes/no)"
read -r confirmation

if [ "$confirmation" = "yes" ]; then
    echo "🔨 Applying Terraform configuration..."
    terraform apply -auto-approve
    echo "✅ Deployment complete!"
else
    echo "❌ Deployment cancelled."
    exit 0
fi

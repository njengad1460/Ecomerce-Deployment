

set -e  # Exit on any error

echo "🚀 Starting Terraform deployment..."

echo "✅ Passwords are now managed externally via AWS console"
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

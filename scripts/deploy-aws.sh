#!/bin/bash

# 🚀 AWS S3 + CloudFront Deployment Script
# Usage: ./scripts/deploy-aws.sh [staging|production]
# 
# Environment Variables (optional):
#   AWS_REGION          - AWS region (default: us-east-1)
#   AWS_PROFILE         - AWS profile to use
#   STAGING_BUCKET      - Staging S3 bucket name
#   PRODUCTION_BUCKET   - Production S3 bucket name
#   STAGING_DISTRIBUTION_ID - Staging CloudFront distribution ID
#   PRODUCTION_DISTRIBUTION_ID - Production CloudFront distribution ID

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    local color=$1
    local message=$2
    echo -e "${color}${message}${NC}"
}

# Function to print error and exit
error_exit() {
    print_status $RED "❌ ERROR: $1"
    exit 1
}

# Function to check command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Parse command line arguments
ENVIRONMENT=${1:-staging}

# Validate environment
if [[ "$ENVIRONMENT" != "staging" && "$ENVIRONMENT" != "production" ]]; then
    error_exit "Invalid environment. Use 'staging' or 'production'"
fi

# Configuration with environment variable fallbacks
AWS_REGION=${AWS_REGION:-"us-east-1"}

if [ "$ENVIRONMENT" = "production" ]; then
    BUCKET_NAME=${PRODUCTION_BUCKET:-"testcicdautomationbucket"}
    DISTRIBUTION_ID=${PRODUCTION_DISTRIBUTION_ID:-"EJL88F0Y5YIDQ"}
    print_status $GREEN "🚀 Deploying to PRODUCTION environment..."
else
    BUCKET_NAME=${STAGING_BUCKET:-"your-staging-bucket-name"}
    DISTRIBUTION_ID=${STAGING_DISTRIBUTION_ID:-"your-staging-cloudfront-distribution-id"}
    print_status $BLUE "🧪 Deploying to STAGING environment..."
fi

print_status $BLUE "📍 AWS Region: $AWS_REGION"
print_status $BLUE "🪣 S3 Bucket: $BUCKET_NAME"

# Check prerequisites
print_status $BLUE "🔍 Checking prerequisites..."

# Check if AWS CLI is installed
if ! command_exists aws; then
    error_exit "AWS CLI is not installed. Please install it first:\n  https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html"
fi

# Check if AWS credentials are configured
if ! aws sts get-caller-identity >/dev/null 2>&1; then
    error_exit "AWS credentials not configured. Please run 'aws configure' first."
fi

# Check if bucket name is configured
if [[ "$BUCKET_NAME" == "your-*-bucket-name" ]]; then
    error_exit "Please configure your S3 bucket name:\n  Set STAGING_BUCKET/PRODUCTION_BUCKET environment variables\n  Or update the script directly"
fi

# Check if bucket exists
if ! aws s3 ls "s3://$BUCKET_NAME" >/dev/null 2>&1; then
    print_status $YELLOW "⚠️  Bucket $BUCKET_NAME doesn't exist. Creating it..."
    aws s3 mb "s3://$BUCKET_NAME" --region "$AWS_REGION"
    
    # Enable static website hosting
    print_status $BLUE "🌐 Enabling static website hosting..."
    aws s3 website "s3://$BUCKET_NAME" \
        --index-document index.html \
        --error-document index.html \
        --region "$AWS_REGION"
    
    print_status $GREEN "✅ Bucket created and configured for static website hosting"
fi

# Build the application
print_status $BLUE "📦 Building React application..."
if ! npm run build; then
    error_exit "Build failed. Please fix the build errors first."
fi

# Check if build directory exists
if [[ ! -d "build" ]]; then
    error_exit "Build directory not found. Build may have failed."
fi

# Sync to S3
print_status $BLUE "☁️  Syncing build files to S3 bucket: $BUCKET_NAME"
aws s3 sync build/ "s3://$BUCKET_NAME" \
    --delete \
    --region "$AWS_REGION" \
    --cache-control "max-age=31536000,public" \
    --exclude "*.html" \
    --exclude "*.json"

# Upload HTML files with no-cache headers (for React Router)
print_status $BLUE "📄 Uploading HTML files with proper cache headers..."
aws s3 cp build/ "s3://$BUCKET_NAME" \
    --recursive \
    --include "*.html" \
    --include "*.json" \
    --cache-control "no-cache,no-store,must-revalidate" \
    --region "$AWS_REGION"

# Invalidate CloudFront cache if distribution ID is configured
if [[ -n "$DISTRIBUTION_ID" && "$DISTRIBUTION_ID" != "your-*-cloudfront-distribution-id" ]]; then
    print_status $BLUE "🔄 Invalidating CloudFront cache..."
    aws cloudfront create-invalidation \
        --distribution-id "$DISTRIBUTION_ID" \
        --paths "/*" \
        --region "$AWS_REGION"
    print_status $GREEN "✅ CloudFront cache invalidation initiated"
else
    print_status $YELLOW "⚠️  CloudFront distribution ID not configured. Skipping cache invalidation."
fi

# Get bucket website endpoint
WEBSITE_ENDPOINT=$(aws s3api get-bucket-website --bucket "$BUCKET_NAME" --region "$AWS_REGION" --query 'WebsiteEndpoint' --output text 2>/dev/null || echo "")

print_status $GREEN "✅ Deployment completed successfully!"
echo ""
print_status $GREEN "🌐 Your site is now available at:"
if [[ -n "$WEBSITE_ENDPOINT" ]]; then
    echo "   http://$WEBSITE_ENDPOINT"
else
    echo "   https://$BUCKET_NAME.s3-website-$AWS_REGION.amazonaws.com"
fi
echo ""
print_status $BLUE "📋 Next steps:"
echo "   1. Configure custom domain (optional)"
echo "   2. Set up CloudFront for better performance"
echo "   3. Configure SSL certificate"
echo "   4. Set up monitoring and alerts"

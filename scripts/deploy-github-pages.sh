#!/bin/bash

# GitHub Pages Deployment Script
# Usage: ./scripts/deploy-github-pages.sh

set -e

echo "🚀 Deploying to GitHub Pages..."

# Check if gh-pages is installed
if ! command -v npx &> /dev/null; then
    echo "❌ npx is not available. Please install Node.js first."
    exit 1
fi

echo "📦 Building application..."
npm run build

echo "📚 Deploying to GitHub Pages..."
npx gh-pages -d build

echo "✅ Deployment completed successfully!"
echo "🌐 Your site should be available at: https://[username].github.io/[repository-name]"
echo "   (or your custom domain if configured)"

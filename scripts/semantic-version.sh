#!/bin/bash

# 🏷️ Semantic Versioning Script
# This script handles automated semantic versioning for CI/CD pipelines
# 
# Usage: ./scripts/semantic-version.sh [OPTIONS]
# Options:
#   --version-type TYPE     Version bump type (patch, minor, major)
#   --commit-message MSG    Custom commit message for version bump
#   --auto-detect          Auto-detect version type from commit messages
#   --dry-run              Show what would be done without making changes
#   --help                 Show this help message

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Default values
VERSION_TYPE=""
COMMIT_MSG=""
AUTO_DETECT=false
DRY_RUN=false
CURRENT_VERSION=""
NEW_VERSION=""
CHANGELOG_CONTENT=""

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

# Function to show help
show_help() {
    cat << EOF
🏷️ Semantic Versioning Script

This script handles automated semantic versioning for CI/CD pipelines.

Usage: ./scripts/semantic-version.sh [OPTIONS]

Options:
  --version-type TYPE     Version bump type (patch, minor, major)
  --commit-message MSG    Custom commit message for version bump
  --auto-detect          Auto-detect version type from commit messages
  --dry-run              Show what would be done without making changes
  --help                 Show this help message

Examples:
  # Auto-detect version type from commit messages
  ./scripts/semantic-version.sh --auto-detect

  # Manual version bump
  ./scripts/semantic-version.sh --version-type minor

  # Custom commit message
  ./scripts/semantic-version.sh --version-type patch --commit-message "Release patch version"

  # Dry run to see what would happen
  ./scripts/semantic-version.sh --version-type major --dry-run

EOF
}

# Function to parse command line arguments
parse_arguments() {
    while [[ $# -gt 0 ]]; do
        case $1 in
            --version-type)
                VERSION_TYPE="$2"
                shift 2
                ;;
            --commit-message)
                COMMIT_MSG="$2"
                shift 2
                ;;
            --auto-detect)
                AUTO_DETECT=true
                shift
                ;;
            --dry-run)
                DRY_RUN=true
                shift
                ;;
            --help)
                show_help
                exit 0
                ;;
            *)
                error_exit "Unknown option: $1"
                ;;
        esac
    done
}

# Function to check prerequisites
check_prerequisites() {
    print_status $BLUE "🔍 Checking prerequisites..."
    
    # Check if we're in a git repository
    if ! git rev-parse --git-dir > /dev/null 2>&1; then
        error_exit "Not in a git repository"
    fi
    
    # Check if package.json exists
    if [[ ! -f "package.json" ]]; then
        error_exit "package.json not found in current directory"
    fi
    
    # Check if npm is available
    if ! command -v npm &> /dev/null; then
        error_exit "npm is not installed or not in PATH"
    fi
    
    # Check if jq is available (for JSON parsing)
    if ! command -v jq &> /dev/null; then
        print_status $YELLOW "⚠️  jq not found. Installing..."
        if command -v apt-get &> /dev/null; then
            sudo apt-get update && sudo apt-get install -y jq
        elif command -v yum &> /dev/null; then
            sudo yum install -y jq
        elif command -v brew &> /dev/null; then
            brew install jq
        else
            error_exit "jq is required but cannot be installed automatically"
        fi
    fi
    
    print_status $GREEN "✅ Prerequisites check passed"
}

# Function to get current version
get_current_version() {
    print_status $BLUE "📋 Getting current version..."
    
    if [[ -f "package.json" ]]; then
        CURRENT_VERSION=$(node -p "require('./package.json').version")
        print_status $GREEN "✅ Current version: $CURRENT_VERSION"
    else
        error_exit "package.json not found"
    fi
}

# Function to auto-detect version type from commit messages
auto_detect_version_type() {
    print_status $BLUE "🔍 Auto-detecting version type from commit messages..."
    
    # Get the latest commit message
    local commit_msg=$(git log --oneline -1 --pretty=format:"%s")
    print_status $CYAN "📝 Latest commit: $commit_msg"
    
    # Check for breaking changes
    if echo "$commit_msg" | grep -q "BREAKING CHANGE\|!:"; then
        VERSION_TYPE="major"
        print_status $YELLOW "🚨 Breaking change detected - Major version bump"
    # Check for new features
    elif echo "$commit_msg" | grep -q "feat:"; then
        VERSION_TYPE="minor"
        print_status $GREEN "✨ New feature detected - Minor version bump"
    # Default to patch for other changes
    else
        VERSION_TYPE="patch"
        print_status $BLUE "🔧 Other changes detected - Patch version bump"
    fi
    
    print_status $GREEN "✅ Auto-detected version type: $VERSION_TYPE"
}

# Function to validate version type
validate_version_type() {
    print_status $BLUE "✅ Validating version type..."
    
    case $VERSION_TYPE in
        "patch"|"minor"|"major")
            print_status $GREEN "✅ Valid version type: $VERSION_TYPE"
            ;;
        *)
            error_exit "Invalid version type: $VERSION_TYPE. Must be patch, minor, or major"
            ;;
    esac
}

# Function to bump version
bump_version() {
    print_status $BLUE "🚀 Bumping version from $CURRENT_VERSION..."
    
    if [[ "$DRY_RUN" == "true" ]]; then
        print_status $YELLOW "🔍 DRY RUN: Would bump version to $VERSION_TYPE"
        case $VERSION_TYPE in
            "major")
                NEW_VERSION=$(echo $CURRENT_VERSION | awk -F. '{print $1+1 ".0.0"}')
                ;;
            "minor")
                NEW_VERSION=$(echo $CURRENT_VERSION | awk -F. '{print $1 "." $2+1 ".0"}')
                ;;
            "patch")
                NEW_VERSION=$(echo $CURRENT_VERSION | awk -F. '{print $1 "." $2 "." $3+1}')
                ;;
        esac
        print_status $GREEN "🔍 DRY RUN: Would bump to version $NEW_VERSION"
        return
    fi
    
    # Use npm to bump version
    case $VERSION_TYPE in
        "major")
            NEW_VERSION=$(npm version major --no-git-tag-version)
            ;;
        "minor")
            NEW_VERSION=$(npm version minor --no-git-tag-version)
            ;;
        "patch")
            NEW_VERSION=$(npm version patch --no-git-tag-version)
            ;;
    esac
    
    # Remove 'v' prefix if present
    NEW_VERSION=${NEW_VERSION#v}
    
    print_status $GREEN "✅ Version bumped from $CURRENT_VERSION to $NEW_VERSION ($VERSION_TYPE)"
}

# Function to generate changelog
generate_changelog() {
    print_status $BLUE "📝 Generating changelog..."
    
    if [[ "$DRY_RUN" == "true" ]]; then
        print_status $YELLOW "🔍 DRY RUN: Would generate changelog for version $NEW_VERSION"
        return
    fi
    
    # Get the last tag for changelog generation
    local last_tag=$(git describe --tags --abbrev=0 2>/dev/null || echo "")
    local changelog_file="CHANGELOG.md"
    
    # Create temporary changelog
    local temp_changelog="CHANGELOG.md.tmp"
    
    # Header for new version
    echo "## [$NEW_VERSION] - $(date +%Y-%m-%d)" > "$temp_changelog"
    echo "" >> "$temp_changelog"
    
    # Breaking changes section
    if [[ "$VERSION_TYPE" == "major" ]]; then
        echo "### 🚨 Breaking Changes" >> "$temp_changelog"
        if [[ -n "$last_tag" ]]; then
            git log --oneline --grep="BREAKING CHANGE\|!:" "$last_tag"..HEAD >> "$temp_changelog" 2>/dev/null || echo "No breaking changes" >> "$temp_changelog"
        else
            git log --oneline --grep="BREAKING CHANGE\|!:" >> "$temp_changelog" 2>/dev/null || echo "No breaking changes" >> "$temp_changelog"
        fi
        echo "" >> "$temp_changelog"
    fi
    
    # New features section
    echo "### ✨ New Features" >> "$temp_changelog"
    if [[ -n "$last_tag" ]]; then
        git log --oneline --grep="feat:" "$last_tag"..HEAD >> "$temp_changelog" 2>/dev/null || echo "No new features" >> "$temp_changelog"
    else
        git log --oneline --grep="feat:" >> "$temp_changelog" 2>/dev/null || echo "No new features" >> "$temp_changelog"
    fi
    echo "" >> "$temp_changelog"
    
    # Bug fixes section
    echo "### 🐛 Bug Fixes" >> "$temp_changelog"
    if [[ -n "$last_tag" ]]; then
        git log --oneline --grep="fix:" "$last_tag"..HEAD >> "$temp_changelog" 2>/dev/null || echo "No bug fixes" >> "$temp_changelog"
    else
        git log --oneline --grep="fix:" >> "$temp_changelog" 2>/dev/null || echo "No bug fixes" >> "$temp_changelog"
    fi
    echo "" >> "$temp_changelog"
    
    # Documentation section
    echo "### 📚 Documentation" >> "$temp_changelog"
    if [[ -n "$last_tag" ]]; then
        git log --oneline --grep="docs:" "$last_tag"..HEAD >> "$temp_changelog" 2>/dev/null || echo "No documentation changes" >> "$temp_changelog"
    else
        git log --oneline --grep="docs:" >> "$temp_changelog" 2>/dev/null || echo "No documentation changes" >> "$temp_changelog"
    fi
    echo "" >> "$temp_changelog"
    
    # Style and refactor section
    echo "### 🎨 Style & Refactor" >> "$temp_changelog"
    if [[ -n "$last_tag" ]]; then
        git log --oneline --grep="style:\|refactor:" "$last_tag"..HEAD >> "$temp_changelog" 2>/dev/null || echo "No style or refactor changes" >> "$temp_changelog"
    else
        git log --oneline --grep="style:\|refactor:" >> "$temp_changelog" 2>/dev/null || echo "No style or refactor changes" >> "$temp_changelog"
    fi
    echo "" >> "$temp_changelog"
    
    # Test section
    echo "### 🧪 Tests" >> "$temp_changelog"
    if [[ -n "$last_tag" ]]; then
        git log --oneline --grep="test:" "$last_tag"..HEAD >> "$temp_changelog" 2>/dev/null || echo "No test changes" >> "$temp_changelog"
    else
        git log --oneline --grep="test:" >> "$temp_changelog" 2>/dev/null || echo "No test changes" >> "$temp_changelog"
    fi
    echo "" >> "$temp_changelog"
    
    # Chore section
    echo "### 🔧 Chores" >> "$temp_changelog"
    if [[ -n "$last_tag" ]]; then
        git log --oneline --grep="chore:" "$last_tag"..HEAD >> "$temp_changelog" 2>/dev/null || echo "No chore changes" >> "$temp_changelog"
    else
        git log --oneline --grep="chore:" >> "$temp_changelog" 2>/dev/null || echo "No chore changes" >> "$temp_changelog"
    fi
    echo "" >> "$temp_changelog"
    
    # Read existing changelog and prepend new version
    if [[ -f "$changelog_file" ]]; then
        cat "$changelog_file" >> "$temp_changelog"
    fi
    
    # Replace original changelog
    mv "$temp_changelog" "$changelog_file"
    
    # Set changelog content for output
    CHANGELOG_CONTENT=$(cat "$changelog_file")
    
    print_status $GREEN "✅ Changelog generated for version $NEW_VERSION"
}

# Function to commit changes
commit_changes() {
    print_status $BLUE "💾 Committing version changes..."
    
    if [[ "$DRY_RUN" == "true" ]]; then
        print_status $YELLOW "🔍 DRY RUN: Would commit package.json, package-lock.json, and CHANGELOG.md"
        return
    fi
    
    # Configure git if not already configured
    if [[ -z "$(git config user.email)" ]]; then
        git config --local user.email "action@github.com"
        git config --local user.name "GitHub Action"
    fi
    
    # Add changed files
    git add package.json package-lock.json CHANGELOG.md
    
    # Create commit message
    local commit_message="${COMMIT_MSG:-"chore: bump version to $NEW_VERSION [skip ci]"}"
    
    # Commit changes
    git commit -m "$commit_message"
    
    print_status $GREEN "✅ Changes committed: $commit_message"
}

# Function to create git tag
create_git_tag() {
    print_status $BLUE "🏷️ Creating Git tag..."
    
    if [[ "$DRY_RUN" == "true" ]]; then
        print_status $YELLOW "🔍 DRY RUN: Would create tag v$NEW_VERSION"
        return
    fi
    
    # Create annotated tag
    git tag -a "v$NEW_VERSION" -m "Release v$NEW_VERSION"
    
    print_status $GREEN "✅ Git tag v$NEW_VERSION created"
}

# Function to push changes
push_changes() {
    print_status $BLUE "📤 Pushing changes to remote..."
    
    if [[ "$DRY_RUN" == "true" ]]; then
        print_status $YELLOW "🔍 DRY RUN: Would push changes and tags to remote"
        return
    fi
    
    # Push changes
    git push origin HEAD
    
    # Push tags
    git push origin "v$NEW_VERSION"
    
    print_status $GREEN "✅ Changes and tags pushed to remote"
}

# Function to generate output for CI/CD
generate_outputs() {
    print_status $BLUE "📤 Generating CI/CD outputs..."
    
    # Create outputs file for GitHub Actions
    if [[ -n "$GITHUB_OUTPUT" ]]; then
        echo "current_version=$CURRENT_VERSION" >> $GITHUB_OUTPUT
        echo "new_version=$NEW_VERSION" >> $GITHUB_OUTPUT
        echo "version_type=$VERSION_TYPE" >> $GITHUB_OUTPUT
        
        # Set changelog output
        echo "changelog<<EOF" >> $GITHUB_OUTPUT
        echo "$CHANGELOG_CONTENT" >> $GITHUB_OUTPUT
        echo "EOF" >> $GITHUB_OUTPUT
        
        print_status $GREEN "✅ CI/CD outputs generated"
    else
        print_status $YELLOW "⚠️  GITHUB_OUTPUT not set - skipping CI/CD output generation"
    fi
}

# Function to display summary
display_summary() {
    print_status $PURPLE "📊 Version Bump Summary"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "🔢 Version Change: $CURRENT_VERSION → $NEW_VERSION ($VERSION_TYPE)"
    echo "📝 Commit Message: ${COMMIT_MSG:-"chore: bump version to $NEW_VERSION [skip ci]"}"
    echo "🏷️ Git Tag: v$NEW_VERSION"
    echo "📄 Changelog: Updated CHANGELOG.md"
    echo "🔍 Auto-detection: $([[ "$AUTO_DETECT" == "true" ]] && echo "Yes" || echo "No")"
    echo "🔍 Dry Run: $([[ "$DRY_RUN" == "true" ]] && echo "Yes" || echo "No")"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    
    if [[ "$DRY_RUN" == "true" ]]; then
        print_status $YELLOW "🔍 This was a dry run. No changes were made."
    else
        print_status $GREEN "🎉 Version bump completed successfully!"
    fi
}

# Main function
main() {
    print_status $CYAN "🏷️ Starting Semantic Versioning Process"
    echo ""
    
    # Parse command line arguments
    parse_arguments "$@"
    
    # Check prerequisites
    check_prerequisites
    
    # Get current version
    get_current_version
    
    # Determine version type
    if [[ "$AUTO_DETECT" == "true" ]]; then
        auto_detect_version_type
    elif [[ -z "$VERSION_TYPE" ]]; then
        error_exit "Version type not specified. Use --version-type or --auto-detect"
    fi
    
    # Validate version type
    validate_version_type
    
    # Bump version
    bump_version
    
    # Generate changelog
    generate_changelog
    
    # Commit changes (skip if dry run)
    if [[ "$DRY_RUN" != "true" ]]; then
        commit_changes
        create_git_tag
        push_changes
    fi
    
    # Generate CI/CD outputs
    generate_outputs
    
    # Display summary
    echo ""
    display_summary
}

# Run main function with all arguments
main "$@"

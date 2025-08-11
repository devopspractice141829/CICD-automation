# 🏷️ Semantic Versioning in CI/CD

This document explains how semantic versioning is automatically managed in your CI/CD pipeline.

## 🎯 Overview

The CI/CD pipeline now includes **automated semantic versioning** that:

- **Automatically bumps versions** based on commit messages
- **Generates changelogs** from conventional commits
- **Creates Git tags** for releases
- **Integrates with deployment** workflows
- **Sends Teams notifications** for version changes

## 🔄 How It Works

### **Automatic Version Detection**

The pipeline automatically determines version bump type based on commit messages:

| Commit Type | Version Bump | Example |
|-------------|--------------|---------|
| `BREAKING CHANGE` or `!:` | **Major** (1.0.0 → 2.0.0) | `feat!: breaking change` |
| `feat:` | **Minor** (1.0.0 → 1.1.0) | `feat: add new feature` |
| `fix:`, `docs:`, `style:`, `refactor:`, `test:`, `chore:` | **Patch** (1.0.0 → 1.0.1) | `fix: resolve bug` |

### **Version Management Flow**

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Commit Push   │───▶│  Auto-Detect    │───▶│  Version Bump   │
│                 │    │  Version Type   │    │                 │
│                 │    │                 │    │ 🔢 Bump version │
│                 │    │ 🔍 Analyze      │    │ 📝 Generate     │
│                 │    │ commit message  │    │ changelog       │
└─────────────────┘    └─────────────────┘    └─────────────────┘
                                │
                                ▼
                       ┌─────────────────┐
                       │  Git Operations │
                       │                 │
                       │ 🏷️ Create tag   │
                       │ 📤 Push changes │
                       │ 🔄 Update repo  │
                       └─────────────────┘
```

## 🚀 Usage

### **1. Automatic Versioning (Default)**

**Trigger**: Push to `main` branch

```bash
# The pipeline automatically:
# 1. Analyzes your latest commit message
# 2. Determines version bump type
# 3. Bumps version in package.json
# 4. Generates changelog
# 5. Creates Git tag
# 6. Pushes changes back to repository
```

### **2. Using the Semantic Versioning Script**

The CI/CD pipeline uses a dedicated script (`scripts/semantic-version.sh`) for all versioning operations:

```bash
# Script usage examples
./scripts/semantic-version.sh --auto-detect                    # Auto-detect version type
./scripts/semantic-version.sh --version-type minor            # Manual minor version
./scripts/semantic-version.sh --version-type patch --dry-run  # Dry run patch version
./scripts/semantic-version.sh --help                          # Show help

# NPM script shortcuts
npm run version:auto      # Auto-detect version type
npm run version:patch     # Manual patch version
npm run version:minor     # Manual minor version
npm run version:major     # Manual major version
npm run version:dry-run   # Dry run without making changes
npm run version:help      # Show script help
```

**Script Features:**
- **Auto-detection**: Analyzes commit messages to determine version type
- **Manual control**: Specify exact version type when needed
- **Dry run mode**: See what would happen without making changes
- **Comprehensive changelog**: Generates detailed changelog from conventional commits
- **CI/CD integration**: Provides outputs for GitHub Actions
- **Error handling**: Robust error checking and validation
- **Colored output**: Clear visual feedback during execution

### **3. Manual Versioning**

**Trigger**: Manual workflow dispatch

1. Go to **Actions** tab in your repository
2. Select **"CI/CD Pipeline with Semantic Versioning"**
3. Click **"Run workflow"**
4. Choose version type:
   - **Patch**: Bug fixes, documentation updates
   - **Minor**: New features, backward compatible
   - **Major**: Breaking changes

### **3. Commit Message Conventions**

Use these prefixes in your commit messages:

```bash
# Major version (breaking changes)
git commit -m "feat!: breaking change in API"
git commit -m "BREAKING CHANGE: remove deprecated function"

# Minor version (new features)
git commit -m "feat: add user authentication"
git commit -m "feat: implement dark mode"

# Patch version (bug fixes, docs, etc.)
git commit -m "fix: resolve login issue"
git commit -m "docs: update API documentation"
git commit -m "style: improve button styling"
git commit -m "refactor: optimize database queries"
git commit -m "test: add unit tests for auth"
git commit -m "chore: update dependencies"
```

## 📋 Pipeline Jobs

### **Version Job**

```yaml
version:
  name: Semantic Versioning
  runs-on: ubuntu-latest
  if: github.event_name == 'workflow_dispatch' || github.ref == 'refs/heads/main'
  outputs:
    new_version: ${{ steps.semantic-version.outputs.new_version }}
    version_type: ${{ steps.semantic-version.outputs.version_type }}
    changelog: ${{ steps.semantic-version.outputs.changelog }}
```

**What it does:**
1. **Calls semantic versioning script** with appropriate parameters
2. **Auto-detects version type** from commit messages or uses manual input
3. **Bumps version** in `package.json`
4. **Generates changelog** from conventional commits
5. **Creates Git tag** for the new version
6. **Pushes changes** back to repository
7. **Sends Teams notification** about version change

### **Production Deployment**

Production deployment now includes version information:

```yaml
deploy-production:
  if: github.event_name == 'release' || startsWith(github.ref, 'refs/tags/v')
  # Deploys when:
  # - GitHub release is published, OR
  # - Git tag starting with 'v' is pushed
```

## 📝 Changelog Generation

### **Automatic Changelog Structure**

```markdown
## [1.2.0] - 2024-01-15

### 🚨 Breaking Changes
- feat!: breaking change in API

### ✨ New Features
- feat: add user authentication
- feat: implement dark mode

### 🐛 Bug Fixes
- fix: resolve login issue
- fix: handle null values

### 📚 Documentation
- docs: update API documentation
- docs: add deployment guide

### 🧪 Tests
- test: add unit tests for auth
- test: improve coverage

### 🔧 Chores
- chore: update dependencies
- chore: bump version to 1.2.0
```

### **Changelog Categories**

- **🚨 Breaking Changes**: Major version changes
- **✨ New Features**: Minor version additions
- **🐛 Bug Fixes**: Bug resolutions
- **📚 Documentation**: Documentation updates
- **🎨 Style**: Code style changes
- **♻️ Refactor**: Code refactoring
- **🧪 Tests**: Test additions/changes
- **🔧 Chores**: Maintenance tasks

## 🔧 Configuration

### **Required Setup**

1. **Conventional Commits**: Use proper commit message prefixes
2. **Git Permissions**: Ensure workflow can push to repository
3. **Branch Protection**: Configure main branch protection rules

### **Script Architecture**

The semantic versioning script (`scripts/semantic-version.sh`) is designed with a modular architecture:

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Input        │───▶│  Processing     │───▶│   Output        │
│   Parsing      │    │  Pipeline       │    │   Generation    │
│                 │    │                 │    │                 │
│ • Arguments    │    │ • Prerequisites │    │ • Version bump  │
│ • Auto-detect  │    │ • Validation    │    │ • Changelog     │
│ • Manual type  │    │ • Version logic │    │ • Git operations│
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

**Core Functions:**
- **`parse_arguments()`**: Handles command line options
- **`check_prerequisites()`**: Validates environment and tools
- **`auto_detect_version_type()`**: Analyzes commit messages
- **`bump_version()`**: Updates package.json version
- **`generate_changelog()`**: Creates comprehensive changelog
- **`commit_changes()`**: Commits version changes
- **`create_git_tag()`**: Creates Git tags
- **`push_changes()`**: Pushes to remote repository
- **`generate_outputs()`**: Provides CI/CD outputs

### **Environment Variables**

- `GITHUB_TOKEN`: Automatically provided by GitHub
- `NODE_VERSION`: Node.js version for npm commands

### **Repository Secrets**

No additional secrets required for versioning (uses `GITHUB_TOKEN`).

## 📊 Version History

### **Tracking Versions**

```bash
# View all tags
git tag -l

# View tag details
git show v1.2.0

# View version history
git log --oneline --decorate
```

### **Package.json Version**

The `package.json` version is automatically updated:

```json
{
  "name": "cicd-react-app",
  "version": "1.2.0",  // Auto-updated by pipeline
  "description": "React application with automated CI/CD pipeline"
}
```

## 🚨 Breaking Changes

### **How to Handle Breaking Changes**

1. **Use proper commit prefix**:
   ```bash
   git commit -m "feat!: breaking change in API"
   # OR
   git commit -m "BREAKING CHANGE: remove deprecated function"
   ```

2. **Pipeline automatically**:
   - Detects breaking change
   - Bumps major version
   - Generates breaking change section in changelog
   - Sends Teams notification

3. **Update documentation** to reflect breaking changes

## 🔄 Workflow Integration

### **Version Job Dependencies**

The version job runs independently and doesn't block other jobs:

```yaml
# Other jobs can run in parallel
quality:     # Code quality checks
build:       # Build application
osv-scan:    # Security scanning
deploy-*:    # Deployments
```

### **Deployment Triggers**

- **Staging**: Deploys on `develop` branch push
- **Production**: Deploys on:
  - GitHub release publication
  - Git tag push (starting with 'v')

## 🧪 Testing Versioning

### **Local Testing**

```bash
# Test version bump locally using the script
npm run version:auto          # Auto-detect from commit messages
npm run version:patch         # Manual patch version
npm run version:minor         # Manual minor version
npm run version:major         # Manual major version
npm run version:dry-run       # See what would happen without making changes

# Show script help
npm run version:help

# Legacy npm commands (still work)
npm version patch --no-git-tag-version
npm version minor --no-git-tag-version
npm version major --no-git-tag-version

# Reset version if needed
npm version 1.0.0 --no-git-tag-version
```

### **Pipeline Testing**

1. **Make a commit** with conventional commit message
2. **Push to main branch** to trigger automatic versioning
3. **Check Teams notifications** for version bump
4. **Verify changes** in repository

## 🔍 Troubleshooting

### **Common Issues**

1. **Version not bumped**:
   - Check commit message format
   - Verify push to main branch
   - Check workflow logs

2. **Changelog not generated**:
   - Ensure conventional commit format
   - Check Git history depth
   - Verify file permissions

3. **Git operations failed**:
   - Check GITHUB_TOKEN permissions
   - Verify branch protection rules
   - Check repository access

### **Debug Commands**

```bash
# Check current version
node -p "require('./package.json').version"

# View commit history
git log --oneline -10

# Check tags
git tag -l

# View changelog
cat CHANGELOG.md
```

## 📈 Best Practices

### **1. Commit Message Standards**

- **Always use conventional commit prefixes**
- **Be descriptive** in commit messages
- **Use breaking change indicators** when needed

### **2. Version Management**

- **Let the pipeline handle versioning** automatically
- **Use manual versioning** only when necessary
- **Review changelog** before releases

### **3. Release Process**

- **Test in staging** before production
- **Review breaking changes** carefully
- **Update documentation** for major versions

### **4. Team Communication**

- **Notify team** of major version changes
- **Document breaking changes** clearly
- **Coordinate releases** with stakeholders

## 🔮 Advanced Features

### **Custom Version Logic**

You can customize version detection by modifying the workflow:

```yaml
- name: Custom Version Detection
  run: |
    # Add your custom logic here
    # Example: Check for specific keywords
    if echo "$COMMIT_MSG" | grep -q "HOTFIX"; then
      echo "version_type=patch" >> $GITHUB_OUTPUT
    fi
```

### **Multiple Environment Support**

Extend versioning to support multiple environments:

```yaml
- name: Environment-Specific Versioning
  run: |
    if [ "${{ github.ref }}" == "refs/heads/staging" ]; then
      # Staging-specific version logic
    elif [ "${{ github.ref }}" == "refs/heads/main" ]; then
      # Production version logic
    fi
```

## 📚 Resources

- [Conventional Commits](https://www.conventionalcommits.org/)
- [Semantic Versioning](https://semver.org/)
- [GitHub Actions](https://docs.github.com/en/actions)
- [npm version](https://docs.npmjs.com/cli/v8/commands/npm-version)

## 🤝 Support

For versioning issues:

1. **Check workflow logs** in GitHub Actions
2. **Verify commit message format**
3. **Check repository permissions**
4. **Review branch protection rules**
5. **Create issue** in repository

---

**Happy Versioning! 🏷️**

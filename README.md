# 🚀 CI/CD React Application

A fully automated CI/CD pipeline for React applications using GitHub Actions and modern deployment platforms.

## ✨ Features

- **🔧 Automated CI/CD Pipeline** - GitHub Actions workflow for testing, building, and deployment
- **📝 Code Quality** - ESLint, Prettier, and TypeScript for consistent code
- **🧪 Testing** - Jest for unit tests and Cypress for E2E testing
- **🚀 Multi-Environment** - Staging and production deployment automation
- **📊 Coverage Reports** - Automated test coverage reporting
- **🔒 Security** - Security audits and best practices
- **🛡️ OSV Vulnerability Scanning** - Comprehensive dependency vulnerability scanning
- **🔔 Microsoft Teams Notifications** - Real-time pipeline status updates
- **🏷️ Semantic Versioning** - Automated version management and changelog generation
- **☁️ Multi-Platform Deployment** - Support for Netlify, Vercel, AWS S3, and GitHub Pages

## 🏗️ Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Development   │    │   Staging       │    │   Production    │
│                 │    │                 │    │                 │
│  npm start      │───▶│  Auto Deploy    │───▶│  Release       │
│  npm test       │    │  (develop)      │    │  Deploy        │
│  npm run lint   │    │                 │    │  (main)        │
│  security:scan  │    │                 │    │                 │
│  🔔 Teams      │    │  🔔 Teams      │    │  🔔 Teams      │
│  Notifications  │    │  Notifications  │    │  Notifications  │
│  🏷️ Versioning │    │  🏷️ Versioning │    │  🏷️ Versioning │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

## 🚀 Quick Start

### Prerequisites

- Node.js 18+
- GitHub account
- Deployment platform account (Netlify, Vercel, AWS, etc.)
- Microsoft Teams channel with webhook (for notifications)

### Local Development

1. **Clone the repository**
   ```bash
   git clone <your-repo-url>
   cd cicd-react-app
   ```

2. **Install dependencies**
   ```bash
   npm install
   ```

3. **Start development server**
   ```bash
   npm start
   ```

4. **Run tests**
   ```bash
   npm test
   npm run lint
   npm run type-check
   ```

5. **Run security scan**
   ```bash
   npm run security:scan
   ```

6. **Preview production build**
   ```bash
   npm run preview
   ```

## 🔄 CI/CD Pipeline

### Workflow Triggers

- **Push to main/develop** - Triggers quality checks, build, and versioning
- **Pull Request** - Runs tests and quality checks
- **Release** - Deploys to production
- **Manual Dispatch** - Manual version bump and deployment

### Pipeline Stages

1. **Semantic Versioning** 🏷️ **NEW**
   - Automatic version detection from commit messages
   - Version bumping (patch, minor, major)
   - Changelog generation from conventional commits
   - Git tag creation and repository updates

2. **Code Quality & Testing**
   - ESLint code quality checks
   - Prettier formatting validation
   - TypeScript type checking
   - Unit tests with coverage
   - Coverage report upload

3. **Build & Security**
   - Application build
   - Security audit (npm audit)
   - Build artifact upload

4. **OSV Vulnerability Scan**
   - Comprehensive dependency vulnerability scanning
   - Severity-based pipeline blocking (Critical = Fail)
   - Color-coded ASCII table results
   - Detailed vulnerability reporting

5. **Deployment**
   - **Staging**: Auto-deploy on develop branch
   - **Production**: Deploy on release creation or version tag

6. **E2E Testing** (Optional)
   - Cypress tests against staging environment

7. **Teams Notifications**
   - Real-time job status updates
   - Deployment success/failure alerts
   - Security vulnerability notifications
   - Version change notifications

## 🏷️ Semantic Versioning

### Automatic Version Management

The pipeline automatically manages versions based on your commit messages:

| Commit Type | Version Bump | Example |
|-------------|--------------|---------|
| `BREAKING CHANGE` or `!:` | **Major** (1.0.0 → 2.0.0) | `feat!: breaking change` |
| `feat:` | **Minor** (1.0.0 → 1.1.0) | `feat: add new feature` |
| `fix:`, `docs:`, `style:`, `refactor:`, `test:`, `chore:` | **Patch** (1.0.0 → 1.0.1) | `fix: resolve bug` |

### Usage Examples

```bash
# Major version (breaking changes)
git commit -m "feat!: breaking change in API"

# Minor version (new features)
git commit -m "feat: add user authentication"

# Patch version (bug fixes, docs, etc.)
git commit -m "fix: resolve login issue"
git commit -m "docs: update API documentation"
```

### Manual Version Control

You can also manually trigger version bumps:
1. Go to **Actions** tab
2. Select **"CI/CD Pipeline with Semantic Versioning"**
3. Click **"Run workflow"**
4. Choose version type (patch, minor, major)

For detailed versioning information, see [SEMANTIC-VERSIONING.md](./SEMANTIC-VERSIONING.md).

## 🛡️ Security Features

### OSV Vulnerability Scanning

The pipeline includes automated OSV (Open Source Vulnerabilities) scanning that:

- **Scans all dependencies** for known vulnerabilities
- **Categorizes by severity**: Critical, High, Medium, Low
- **Fails pipeline** on Critical vulnerabilities
- **Provides detailed reports** with remediation guidance
- **Integrates with CI/CD** for automated security checks

#### Severity Levels:
- 🔴 **CRITICAL**: Pipeline fails, immediate action required
- 🟠 **HIGH**: Warning, address within 24-48 hours
- 🟡 **MEDIUM**: Info, consider addressing
- 🔵 **LOW**: Info, monitor for updates

#### Local Security Commands:
```bash
# Run security scan (fails on critical)
npm run security:scan

# Run security scan (doesn't fail)
npm run security:scan:no-fail

# Run CI version locally
npm run security:scan:ci

# Run npm audit
npm run security:audit
```

For detailed security information, see [SECURITY.md](./SECURITY.md).

## 🔔 Teams Notifications

### Real-Time Pipeline Updates

The CI/CD pipeline automatically sends Microsoft Teams notifications for:

- **Job Status**: Start, success, and failure of all pipeline jobs
- **Deployment Events**: Deployment start, success, and failure
- **Security Alerts**: Critical vulnerability detections
- **Build Results**: Build success and failure notifications
- **Version Changes**: Version bumps and releases

### Setup Instructions

1. **Create Teams Webhook**:
   - Go to your Teams channel → Connectors → Incoming Webhook
   - Configure and copy the webhook URL

2. **Add GitHub Secret**:
   - Repository → Settings → Secrets → Actions
   - Add `TEAMS_WEBHOOK_URL` with your webhook URL

3. **Test Notifications**:
   ```bash
   # Test locally
   export TEAMS_WEBHOOK_URL="your-webhook-url"
   npm run notify:teams:test
   ```

For detailed Teams notification setup, see [TEAMS-NOTIFICATIONS.md](./TEAMS-NOTIFICATIONS.md).

## 🚀 Deployment Options

### 1. GitHub Pages (Easiest)
```bash
# Deploy to GitHub Pages
npm run deploy:staging
npm run deploy:production
```

### 2. Netlify
- Connect your GitHub repository to Netlify
- Netlify will automatically build and deploy on every push
- Configuration: `netlify.toml`

### 3. Vercel
- Connect your GitHub repository to Vercel
- Vercel will automatically build and deploy on every push
- Configuration: `vercel.json`

### 4. AWS S3 + CloudFront (Recommended for Production)
```bash
# Deploy to AWS S3
npm run deploy:aws:staging
npm run deploy:aws:production
```

**Setup**: See [AWS-SETUP.md](./AWS-SETUP.md) for complete setup instructions.
**Guide**: See [AWS-DEPLOYMENT.md](./AWS-DEPLOYMENT.md) for deployment details.

### 5. Custom Deployment
Edit the deployment steps in `.github/workflows/ci-cd.yml` to match your platform.

## 📁 Project Structure

```
├── .github/
│   └── workflows/
│       └── ci-cd.yml          # Main CI/CD pipeline with versioning
├── public/
│   └── index.html             # HTML template
├── src/
│   ├── App.tsx                # Main App component
│   ├── App.css                # App styles
│   ├── index.tsx              # Entry point
│   └── index.css              # Global styles
├── scripts/
│   ├── deploy-aws.sh          # AWS S3 deployment script
│   ├── deploy-github-pages.sh # GitHub Pages deployment script
│   ├── osv-scan.sh            # OSV vulnerability scanner
│   ├── osv-scan-ci.sh         # CI/CD OSV scanner
│   ├── notify-teams.sh        # Teams notification script
│   ├── teams-notify.sh        # Advanced Teams notification
│   └── semantic-version.sh    # Semantic versioning script
├── .eslintrc.js               # ESLint configuration
├── .prettierrc                # Prettier configuration
├── tsconfig.json              # TypeScript configuration
├── netlify.toml               # Netlify configuration
├── vercel.json                # Vercel configuration
├── SECURITY.md                # Security documentation
├── TEAMS-NOTIFICATIONS.md     # Teams notification guide
├── SEMANTIC-VERSIONING.md     # Semantic versioning guide
├── AWS-DEPLOYMENT.md          # AWS deployment guide
├── AWS-SETUP.md               # AWS setup instructions
└── package.json                # Dependencies and scripts
```

## ⚙️ Configuration

### Environment Variables

- `NODE_VERSION`: Node.js version (default: 18)

### GitHub Secrets

The following secrets are automatically available:
- `GITHUB_TOKEN`: GitHub token for repository access

**Required for Teams notifications:**
- `TEAMS_WEBHOOK_URL`: Microsoft Teams webhook URL

### Custom Deployment

To customize deployment for your environment:

1. **Edit deployment steps** in `.github/workflows/ci-cd.yml`
2. **Add environment-specific secrets** in GitHub repository settings
3. **Configure deployment commands** for your platform

## 🧪 Testing

### Unit Tests
```bash
npm test                    # Run tests once
npm run test:watch         # Run tests in watch mode
```

### E2E Tests
```bash
npm run e2e                # Run Cypress tests
npm run e2e:open          # Open Cypress UI
```

### Code Quality
```bash
npm run lint               # Run ESLint
npm run lint:fix          # Fix ESLint issues
npm run format            # Format with Prettier
npm run type-check        # TypeScript check
```

### Security Testing
```bash
npm run security:scan     # OSV vulnerability scan
npm run security:audit    # npm security audit
```

### Teams Notifications
```bash
npm run notify:teams      # Basic notification script
npm run notify:teams:test # Test notification
```

### Version Management
```bash
# Auto-detect version type from commit messages
npm run version:auto

# Manual version bumps
npm run version:patch
npm run version:minor
npm run version:major

# Dry run to see what would happen
npm run version:dry-run

# Show help
npm run version:help

# Legacy npm commands (still work)
npm version patch --no-git-tag-version
npm version minor --no-git-tag-version
npm version major --no-git-tag-version
```

## 📊 Monitoring & Notifications

### Health Checks
- Application health endpoint: `/health` (if implemented)

### Security Monitoring
- **OSV Scan Results**: Available as CI/CD artifacts
- **Vulnerability Reports**: Detailed JSON and text summaries
- **Pipeline Status**: Automatic blocking on critical issues

### Teams Notifications
- **Real-time Updates**: Instant pipeline status notifications
- **Rich Information**: Job details, commit info, and action links
- **Interactive Messages**: Click to view runs, commits, and more
- **Version Updates**: Automatic notifications for version changes

### Other Notifications
Add notification logic in deployment steps:
- Slack notifications
- Microsoft Teams
- Email alerts
- Custom webhooks

## 🔒 Security Features

- **OSV Vulnerability Scanning** - Comprehensive dependency scanning
- **Pipeline Blocking** - Automatic failure on critical vulnerabilities
- **npm Audit Integration** - Additional security checks
- **Environment Isolation** - Secure deployment practices
- **Secret Management** - GitHub secrets integration

## 🚀 Deployment Examples

### GitHub Pages
```bash
# Install gh-pages globally
npm install -g gh-pages

# Deploy
gh-pages -d build
```

### Netlify CLI
```bash
# Install Netlify CLI
npm install -g netlify-cli

# Deploy
netlify deploy --dir=build --prod
```

### AWS S3
```bash
# Configure AWS CLI
aws configure

# Deploy
aws s3 sync build/ s3://your-bucket-name --delete
```

## 📈 Best Practices

1. **Branch Protection**: Protect main and develop branches
2. **Required Reviews**: Require PR reviews before merge
3. **Status Checks**: Require CI checks to pass
4. **Environment Protection**: Use GitHub environments for staging/production
5. **Security First**: Run security scans before deployment
6. **Rollback Strategy**: Implement automated rollback mechanisms
7. **Monitoring**: Set up application and infrastructure monitoring
8. **Team Communication**: Use Teams notifications for real-time updates
9. **Semantic Versioning**: Use conventional commit messages for automatic versioning
10. **Changelog Management**: Review generated changelogs before releases

## 🐛 Troubleshooting

### Common Issues

1. **Build Failures**
   - Check Node.js version compatibility
   - Verify all dependencies are installed
   - Check for TypeScript errors

2. **Security Scan Failures**
   - Review OSV scan results
   - Update vulnerable packages
   - Check scan configuration

3. **Deployment Failures**
   - Check environment secrets
   - Verify deployment permissions
   - Check target environment status

4. **Teams Notifications Not Working**
   - Verify `TEAMS_WEBHOOK_URL` secret is set
   - Check webhook URL is valid
   - Review notification script logs

5. **Version Not Bumping**
   - Check commit message format (use conventional commits)
   - Verify push to main branch
   - Check workflow logs for errors

### Debug Commands

```bash
# Check build locally
npm run build

# Run tests locally
npm test
npm run lint

# Run security scan
npm run security:scan

# Test Teams notifications
npm run notify:teams:test

# Check current version
node -p "require('./package.json').version"

# Preview production build
npm run preview
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Use conventional commit messages for automatic versioning
5. Run tests and quality checks
6. Run security scan
7. Test Teams notifications
8. Submit a pull request

## 📄 License

This project is licensed under the MIT License.

## 🆘 Support

For issues and questions:
- Check the troubleshooting section
- Review GitHub Actions logs
- Check security scan results
- Verify Teams notification setup
- Check semantic versioning logs
- Create an issue in the repository

---

**Happy Coding! 🚀**

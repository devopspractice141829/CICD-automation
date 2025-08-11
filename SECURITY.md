# 🔒 Security Documentation

This document outlines the security measures and vulnerability scanning implemented in this CI/CD React application.

## 🛡️ Security Features

### 1. OSV Vulnerability Scanning

**OSV (Open Source Vulnerabilities)** is a comprehensive vulnerability database and scanning tool that identifies security issues in your dependencies.

#### What OSV Scans:
- **Package Dependencies**: npm packages, Python packages, Go modules, etc.
- **Lock Files**: package-lock.json, yarn.lock, requirements.txt, etc.
- **Container Images**: Docker images and their layers
- **Git Repositories**: Known vulnerabilities in specific commits

#### Severity Levels:
- 🔴 **CRITICAL**: Immediate action required, high risk of exploitation
- 🟠 **HIGH**: High priority, should be addressed quickly
- 🟡 **MEDIUM**: Moderate risk, consider addressing
- 🔵 **LOW**: Low risk, monitor for updates

### 2. Automated Security Checks

#### CI/CD Pipeline Integration:
- **Automatic Scanning**: Runs on every push and pull request
- **Pipeline Blocking**: Critical vulnerabilities fail the pipeline
- **Artifact Storage**: Scan results saved for review
- **Detailed Reporting**: Comprehensive vulnerability information

#### Local Development:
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

## 🔍 OSV Scanner Details

### Script Structure

The project includes two OSV scanning scripts:

1. **`scripts/osv-scan.sh`** - General-purpose script for local development
2. **`scripts/osv-scan-ci.sh`** - CI/CD optimized script for GitHub Actions

### Installation

The OSV scanner is automatically installed in the CI/CD pipeline. For local development:

```bash
# Linux (x86_64)
curl -L https://github.com/google/osv-scanner/releases/latest/download/osv-scanner_linux_amd64 -o osv-scanner
chmod +x osv-scanner
sudo mv osv-scanner /usr/local/bin/

# macOS (Intel)
curl -L https://github.com/google/osv-scanner/releases/latest/download/osv-scanner_darwin_amd64 -o osv-scanner
chmod +x osv-scanner
sudo mv osv-scanner /usr/local/bin/

# macOS (Apple Silicon)
curl -L https://github.com/google/osv-scanner/releases/latest/download/osv-scanner_darwin_arm64 -o osv-scanner
chmod +x osv-scanner
sudo mv osv-scanner /usr/local/bin/
```

### Usage

#### Local Development Script:
```bash
# Basic scan
./scripts/osv-scan.sh

# Don't fail on critical vulnerabilities
./scripts/osv-scan.sh --no-fail-on-critical

# Custom output directory
./scripts/osv-scan.sh --output-dir ./security-results

# Scan specific directory
./scripts/osv-scan.sh --scan-dir ./src
```

#### CI/CD Script:
```bash
# Run CI version (optimized for GitHub Actions)
./scripts/osv-scan-ci.sh
```

## 📊 Scan Results Format

### ASCII Table Output

```
┌─────────────┬─────────┬─────────────┐
│ Severity    │ Count   │ Status      │
├─────────────┼─────────┼─────────────┤
│ 🔴 CRITICAL │ 2       │ ❌ FAIL      │
│ 🟠 HIGH     │ 1       │ ⚠️  WARN      │
│ 🟡 MEDIUM   │ 0       │ ℹ️  INFO      │
│ 🔵 LOW      │ 3       │ ℹ️  INFO      │
└─────────────┴─────────┴─────────────┘
```

### JSON Output Structure

```json
{
  "vulns": [
    {
      "id": "GHSA-xxxx-xxxx-xxxx",
      "package": {
        "name": "package-name",
        "ecosystem": "npm"
      },
      "severity": "CRITICAL",
      "summary": "Vulnerability description",
      "modified": "2024-01-01T00:00:00Z",
      "details": "Detailed vulnerability information"
    }
  ]
}
```

## 🚨 Pipeline Failure Conditions

### Critical Vulnerabilities
- **Pipeline Status**: ❌ FAILED
- **Action Required**: Immediate package updates
- **Deployment**: Blocked until resolved

### High Vulnerabilities
- **Pipeline Status**: ⚠️ WARNING
- **Action Required**: Address within 24-48 hours
- **Deployment**: Allowed but monitored

### Medium/Low Vulnerabilities
- **Pipeline Status**: ℹ️ INFO
- **Action Required**: Monitor and update when convenient
- **Deployment**: Allowed

## 🔧 Configuration

### CI/CD Workflow

The OSV scan is configured in `.github/workflows/ci-cd.yml`:

```yaml
- name: Run OSV Vulnerability Scan
  id: osv-scan
  run: |
    # Make the CI script executable
    chmod +x scripts/osv-scan-ci.sh
    
    # Run OSV scan using the dedicated CI script
    ./scripts/osv-scan-ci.sh
```

### Local Scripts

Customize scanning behavior in `scripts/osv-scan.sh`:

```bash
# Fail on critical vulnerabilities (default)
./scripts/osv-scan.sh --fail-on-critical

# Don't fail on critical vulnerabilities
./scripts/osv-scan.sh --no-fail-on-critical

# Custom output directory
./scripts/osv-scan.sh --output-dir ./security-results

# Scan specific directory
./scripts/osv-scan.sh --scan-dir ./src
```

### CI Script

The CI script (`scripts/osv-scan-ci.sh`) is optimized for:
- **GitHub Actions environment**
- **Automatic OSV installation**
- **Pipeline integration**
- **Artifact generation**

## 📋 Vulnerability Response

### 1. Critical Vulnerabilities

**Immediate Actions:**
- Stop deployment pipeline
- Identify affected packages
- Check for available updates
- Test updates in development
- Deploy fixes immediately

**Example Response:**
```bash
# Check for updates
npm update package-name

# Or force latest version
npm install package-name@latest

# Verify fix
npm run security:scan
```

### 2. High Vulnerabilities

**Actions (24-48 hours):**
- Plan update strategy
- Test in staging environment
- Schedule production update
- Monitor for new vulnerabilities

### 3. Medium/Low Vulnerabilities

**Actions (1-2 weeks):**
- Regular dependency updates
- Monitor security advisories
- Update during maintenance windows

## 🛠️ Remediation Strategies

### 1. Package Updates

```bash
# Update all packages
npm update

# Update specific package
npm install package-name@latest

# Check outdated packages
npm outdated
```

### 2. Dependency Pinning

```json
{
  "dependencies": {
    "package-name": "^1.2.3"
  },
  "overrides": {
    "package-name": "1.2.4"
  }
}
```

### 3. Alternative Packages

```bash
# Research alternatives
npm search alternative-package

# Check security scores
npm audit package-name
```

## 📈 Monitoring and Reporting

### 1. CI/CD Artifacts

- **osv-results.json**: Raw scan results
- **osv-summary.txt**: Human-readable summary
- **Retention**: 30 days

### 2. Notifications

Configure notifications in deployment steps:
- Slack channels
- Microsoft Teams
- Email alerts
- Security dashboards

### 3. Regular Scans

- **Automated**: Every push/PR
- **Scheduled**: Daily/weekly scans
- **Manual**: On-demand scanning

## 🔐 Best Practices

### 1. Dependency Management

- Use lock files (package-lock.json)
- Regular dependency updates
- Pin critical dependencies
- Monitor security advisories

### 2. Development Workflow

- Scan before commits
- Review scan results
- Update vulnerable packages
- Test updates thoroughly

### 3. Production Deployment

- Block on critical vulnerabilities
- Monitor high-risk vulnerabilities
- Regular security reviews
- Incident response planning

## 🆘 Troubleshooting

### Common Issues

1. **Scanner Installation Failed**
   ```bash
   # Check architecture
   uname -m
   
   # Manual download
   curl -L [OSV_URL] -o osv-scanner
   ```

2. **Scan Results Empty**
   ```bash
   # Check scan directory
   ls -la
   
   # Verify dependencies
   npm list
   ```

3. **False Positives**
   - Review vulnerability details
   - Check package versions
   - Verify scan configuration

### Debug Commands

```bash
# Check OSV scanner
osv-scanner --version

# Test scan on small directory
osv-scanner --format=json ./package.json

# Verbose output
osv-scanner --verbose .
```

### Script-Specific Issues

1. **Local Script Issues**
   ```bash
   # Check script permissions
   ls -la scripts/osv-scan.sh
   
   # Make executable
   chmod +x scripts/osv-scan.sh
   ```

2. **CI Script Issues**
   ```bash
   # Check CI script
   ls -la scripts/osv-scan-ci.sh
   
   # Test locally
   ./scripts/osv-scan-ci.sh
   ```

## 📚 Resources

- [OSV Scanner Documentation](https://ossf.github.io/osv-scanner/)
- [OSV Database](https://ossf.github.io/osv/)
- [npm Security](https://docs.npmjs.com/about-audit-reports)
- [GitHub Security Advisories](https://docs.github.com/en/code-security/security-advisories)

## 🤝 Support

For security-related issues:
1. Review scan results and logs
2. Check OSV documentation
3. Create security issue in repository
4. Contact security team if needed

---

**Stay Secure! 🔒**

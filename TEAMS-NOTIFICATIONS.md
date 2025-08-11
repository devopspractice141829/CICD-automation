# 🔔 Microsoft Teams Notifications for CI/CD

This document explains how to set up and use Microsoft Teams notifications in your CI/CD pipeline.

## 🎯 Overview

The CI/CD pipeline now includes comprehensive Microsoft Teams notifications that will alert your team about:

- **Job Status**: Start, success, and failure of all pipeline jobs
- **Deployment Events**: Deployment start, success, and failure
- **Security Alerts**: Critical vulnerability detections
- **Build Results**: Build success and failure notifications

## 🚀 Quick Start

### 1. Set Up Teams Webhook

1. **Create a Teams Channel** (or use existing)
2. **Add Webhook Connector**:
   - Click the `...` next to the channel name
   - Select "Connectors"
   - Find "Incoming Webhook" and click "Configure"
   - Give it a name (e.g., "CI/CD Pipeline")
   - Click "Create"
   - Copy the webhook URL

### 2. Configure GitHub Secrets

1. Go to your GitHub repository → Settings → Secrets and variables → Actions
2. Add a new repository secret:
   - **Name**: `TEAMS_WEBHOOK_URL`
   - **Value**: Your Teams webhook URL

### 3. Test Notifications

```bash
# Test locally (requires webhook URL)
export TEAMS_WEBHOOK_URL="your-webhook-url"
npm run notify:teams:test

# Or test with custom message
./scripts/notify-teams.sh "job-success" "Test Job" "success" "Custom message"
```

## 📋 Notification Types

### Job Notifications

| Type | Description | When Sent |
|------|-------------|-----------|
| `job-start` | Job started running | At the beginning of each job |
| `job-success` | Job completed successfully | When job succeeds |
| `job-failure` | Job failed | When job fails |

### Deployment Notifications

| Type | Description | When Sent |
|------|-------------|-----------|
| `deploy-start` | Deployment started | When deployment begins |
| `deploy-success` | Deployment completed | When deployment succeeds |
| `deploy-failure` | Deployment failed | When deployment fails |

### Security Notifications

| Type | Description | When Sent |
|------|-------------|-----------|
| `security-alert` | Security vulnerability detected | When OSV scan finds critical issues |

## 🔧 Configuration

### Environment Variables

The notification system uses these environment variables:

- `TEAMS_WEBHOOK_URL`: Your Teams webhook URL
- `GITHUB_REPOSITORY`: Repository name (auto-set by GitHub)
- `GITHUB_RUN_ID`: Current run ID (auto-set by GitHub)
- `GITHUB_SHA`: Commit SHA (auto-set by GitHub)
- `GITHUB_REF_NAME`: Branch name (auto-set by GitHub)
- `GITHUB_ACTOR`: User who triggered the workflow (auto-set by GitHub)

### GitHub Secrets

Required secrets in your repository:

```yaml
TEAMS_WEBHOOK_URL: "https://your-org.webhook.office.com/webhookb2/..."
```

## 📱 Teams Message Format

### Message Structure

Each notification includes:

- **Activity Title**: Emoji + status message
- **Activity Subtitle**: Job name
- **GitHub Logo**: Repository branding
- **Key Facts**:
  - Status
  - Repository
  - Branch
  - Run Number
  - Commit SHA (shortened)
  - Triggered By (user)

### Interactive Actions

- **View Run**: Link to GitHub Actions run
- **View Commit**: Link to specific commit

### Color Coding

- 🟢 **Green**: Success
- 🔴 **Red**: Failure/Error
- 🔵 **Blue**: Running/In Progress
- 🟡 **Yellow**: Warning/Cancelled

## 🎨 Customization

### Custom Messages

You can customize notification messages in the workflow:

```yaml
- name: Notify Teams - Custom Message
  run: |
    ./scripts/notify-teams.sh "job-success" "Custom Job" "success" "Your custom message here"
```

### Adding New Notification Types

To add new notification types, edit `scripts/notify-teams.sh`:

```bash
# Add to get_notification_details function
"custom-type")
    echo "🎯 Custom Title|Custom message|status|color"
    ;;
```

### Styling Options

The script supports Teams MessageCard formatting:

- **Theme Colors**: Custom hex colors
- **Emojis**: Visual indicators for different types
- **Facts**: Structured information display
- **Actions**: Clickable links and buttons

## 🚨 Notification Triggers

### Automatic Notifications

The pipeline automatically sends notifications for:

1. **Code Quality & Testing**
   - ✅ Success: All quality checks passed
   - ❌ Failure: Quality checks failed

2. **Build & Security**
   - ✅ Success: Build successful, security audit passed
   - ❌ Failure: Build or security audit failed

3. **OSV Vulnerability Scan**
   - ✅ Success: No critical vulnerabilities
   - 🛡️ Security Alert: Critical vulnerabilities detected

4. **Staging Deployment**
   - 🚀 Start: Deployment initiated
   - ✅ Success: Deployment completed
   - ❌ Failure: Deployment failed

5. **Production Deployment**
   - 🚀 Start: Production deployment initiated
   - ✅ Success: Production deployment completed
   - ❌ Failure: Production deployment failed (critical)

6. **E2E Testing**
   - ✅ Success: All tests passed
   - ❌ Failure: Tests failed

### Conditional Notifications

Notifications are sent conditionally:

```yaml
- name: Notify Teams - Job Success
  if: success()  # Only on success
  run: ./scripts/notify-teams.sh "job-success" "Job Name" "success" "Message"

- name: Notify Teams - Job Failure
  if: failure()  # Only on failure
  run: ./scripts/notify-teams.sh "job-failure" "Job Name" "failure" "Message"
```

## 🧪 Testing

### Local Testing

```bash
# Test with webhook URL
export TEAMS_WEBHOOK_URL="your-webhook-url"
npm run notify:teams:test

# Test different notification types
./scripts/notify-teams.sh "job-failure" "Test Job" "failure" "Test failure message"
./scripts/notify-teams.sh "deploy-start" "Staging" "running" "Test deployment start"
```

### Dry Run Mode

To test without sending actual notifications:

```bash
# Set empty webhook URL
export TEAMS_WEBHOOK_URL=""
./scripts/notify-teams.sh "job-success" "Test" "success" "Message"
# Will show "No webhook URL provided" message
```

## 🔍 Troubleshooting

### Common Issues

1. **Notifications Not Sent**
   - Check `TEAMS_WEBHOOK_URL` secret is set
   - Verify webhook URL is valid
   - Check GitHub Actions logs for errors

2. **Webhook URL Invalid**
   - Recreate the webhook in Teams
   - Ensure the channel still exists
   - Check webhook permissions

3. **Partial Information**
   - Verify all GitHub context variables are available
   - Check if running in the correct context (push, PR, release)

### Debug Commands

```bash
# Check script permissions
ls -la scripts/notify-teams.sh

# Make executable
chmod +x scripts/notify-teams.sh

# Test with verbose output
bash -x scripts/notify-teams.sh "job-success" "Test" "success" "Message"
```

### Log Analysis

Check GitHub Actions logs for:

- Script execution errors
- Webhook response codes
- Environment variable values
- Permission issues

## 📊 Monitoring

### Notification Tracking

Monitor notification delivery:

1. **Teams Channel**: Check for incoming messages
2. **GitHub Actions**: Review notification step logs
3. **Webhook Analytics**: Teams may provide delivery statistics

### Performance Metrics

Track notification performance:

- **Delivery Rate**: Successful vs failed notifications
- **Response Time**: How quickly notifications are sent
- **User Engagement**: Click-through rates on action buttons

## 🔐 Security Considerations

### Webhook Security

- **Keep webhook URLs private**: Never commit them to code
- **Use repository secrets**: Store in GitHub Secrets
- **Regular rotation**: Consider rotating webhook URLs periodically
- **Access control**: Limit who can modify webhook settings

### Information Disclosure

Notifications include:

- Repository name
- Branch information
- Commit SHA
- Run details
- User who triggered the workflow

Ensure this information is appropriate for your team's security requirements.

## 📚 Advanced Usage

### Custom Notification Workflows

Create custom notification patterns:

```yaml
- name: Custom Security Alert
  if: contains(github.event.head_commit.message, 'security')
  run: |
    ./scripts/notify-teams.sh "security-alert" "Manual Security Check" "warning" "Security-related commit detected"
```

### Integration with Other Tools

Combine with other notification systems:

```yaml
- name: Notify Multiple Platforms
  run: |
    # Teams notification
    ./scripts/notify-teams.sh "job-success" "Job" "success" "Message"
    
    # Slack notification (if you have both)
    # ./scripts/notify-slack.sh "success" "Message"
    
    # Email notification
    # ./scripts/notify-email.sh "success" "Message"
```

### Scheduled Notifications

For regular status updates:

```yaml
# In a scheduled workflow
- name: Daily Status Report
  run: |
    ./scripts/notify-teams.sh "job-success" "Daily Report" "success" "Pipeline status: All systems operational"
```

## 🤝 Support

### Getting Help

1. **Check logs**: Review GitHub Actions execution logs
2. **Test locally**: Use local testing commands
3. **Verify configuration**: Ensure webhook URL and secrets are correct
4. **Review documentation**: Check this guide and script help

### Script Help

```bash
# Get help for notification script
./scripts/notify-teams.sh --help

# Get help for advanced notification script
./scripts/teams-notify.sh --help
```

### Contributing

To improve the notification system:

1. Fork the repository
2. Make your changes
3. Test thoroughly
4. Submit a pull request

---

**Happy Notifying! 🔔**

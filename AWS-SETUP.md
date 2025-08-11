# 🚀 AWS Setup Guide for CI/CD Pipeline

This guide walks you through setting up AWS infrastructure and configuring your CI/CD pipeline for automated deployments.

## 📋 Prerequisites

- AWS Account with billing enabled
- Administrator access (initially, then we'll create restricted users)
- GitHub repository with your React application

## 🏗️ Step 1: Create AWS Infrastructure

### **1.1 Create S3 Buckets**

```bash
# Install AWS CLI first if you haven't
# Windows: Download from AWS website
# macOS: brew install awscli
# Linux: pip install awscli

# Configure AWS CLI
aws configure

# Create production bucket
aws s3 mb s3://testcicdautomationbucket --region us-east-1

# Enable static website hosting
aws s3 website s3://testcicdautomationbucket \
    --index-document index.html \
    --error-document index.html
```

### **1.2 Configure Bucket Policies**

Create `s3-bucket-policy.json` and update the bucket name if needed:

```json
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "PublicReadGetObject",
            "Effect": "Allow",
            "Principal": "*",
            "Action": "s3:GetObject",
            "Resource": "arn:aws:s3:::testcicdautomationbucket/*"
        }
    ]
}
```

Apply the policy:

```bash
aws s3api put-bucket-policy \
    --bucket testcicdautomationbucket \
    --policy file://s3-bucket-policy.json
```

### **1.3 Create CloudFront Distributions (Optional but Recommended)**

1. Go to [AWS CloudFront Console](https://console.aws.amazon.com/cloudfront/)
2. Click "Create Distribution"
3. **Origin Domain**: Select your S3 bucket
4. **Default Root Object**: `index.html`
5. **Price Class**: "Use Only North America and Europe" (cheaper)
6. **Alternate Domain Names (CNAMEs)**: Leave empty for now
7. **SSL Certificate**: Request a new certificate
8. **Default Cache Behavior**: 
   - Viewer Protocol Policy: "Redirect HTTP to HTTPS"
   - Cache Policy: "CachingDisabled" (for now)
9. **Error Pages**: Create custom error response for 404 → `/index.html`

**Note**: CloudFront takes 15-20 minutes to deploy. Save the Distribution ID for later.

## 🔐 Step 2: Create IAM User for CI/CD

### **2.1 Create IAM User**

1. Go to [IAM Console](https://console.aws.amazon.com/iam/)
2. Click "Users" → "Create user"
3. **User name**: `cicd-deployment-user`
4. **Access type**: "Programmatic access"
5. Click "Next: Permissions"

### **2.2 Attach Policies**

Click "Attach policies directly" and add:

- `AmazonS3FullAccess` (we'll restrict this later)
- `CloudFrontFullAccess` (we'll restrict this later)

**Note**: For production, create a custom policy with minimal permissions.

### **2.3 Create Custom Policy (Recommended)**

Create a file `cicd-iam-policy.json`:

```json
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Action": [
                "s3:GetObject",
                "s3:PutObject",
                "s3:DeleteObject",
                "s3:ListBucket",
                "s3:GetBucketWebsite",
                "s3:PutBucketWebsite"
            ],
            "Resource": [
                "arn:aws:s3:::testcicdautomationbucket",
                "arn:aws:s3:::testcicdautomationbucket/*"
            ]
        },
        {
            "Effect": "Allow",
            "Action": [
                "cloudfront:CreateInvalidation",
                "cloudfront:GetInvalidation",
                "cloudfront:ListInvalidations"
            ],
            "Resource": "*"
        }
    ]
}
```

1. Go to IAM → Policies → "Create policy"
2. Paste the JSON above
3. Name: `CICDDeploymentPolicy`
4. Attach this policy to your user instead of the full access ones

### **2.4 Get Access Keys**

1. After creating the user, click on the username
2. Go to "Security credentials" tab
3. Click "Create access key"
4. **Use case**: "Command Line Interface (CLI)"
5. **Confirmation**: Check the box and click "Next"
6. **Description**: "CI/CD deployment access"
7. Click "Create access key"
8. **IMPORTANT**: Download the CSV file with your keys

## 🔧 Step 3: Configure GitHub Secrets

### **3.1 Add AWS Secrets**

Go to your GitHub repository → Settings → Secrets and variables → Actions

Add these secrets:

```
AWS_ACCESS_KEY_ID=your_access_key_here
AWS_SECRET_ACCESS_KEY=your_secret_key_here
AWS_REGION=us-east-1
PRODUCTION_BUCKET=testcicdautomationbucket
PRODUCTION_DISTRIBUTION_ID=your_production_cloudfront_distribution_id
```

### **3.2 Get CloudFront Distribution IDs**

```bash
# List your CloudFront distributions
aws cloudfront list-distributions --query 'DistributionList.Items[].{Id:Id,DomainName:DomainName,Comment:Comment}'

# Or get specific distribution details
aws cloudfront get-distribution --id your-distribution-id
```

## 🧪 Step 4: Test Local Deployment

### **4.1 Test AWS Credentials**

```bash
# Test if your credentials work
aws sts get-caller-identity

# Test S3 access
aws s3 ls s3://testcicdautomationbucket
```

### **4.2 Test Deployment Script**

```bash
# Make script executable
chmod +x scripts/deploy-aws.sh

# Test production deployment
PRODUCTION_BUCKET=testcicdautomationbucket ./scripts/deploy-aws.sh production
```

## 🚀 Step 5: Test CI/CD Pipeline

### **5.1 Push to Develop Branch**

```bash
git add .
git commit -m "feat: add AWS deployment configuration"
git push origin develop
```

### **5.2 Monitor GitHub Actions**

1. Go to your repository → Actions tab
2. Watch the workflow run
3. Check each job:
   - Quality checks
   - Build
   - OSV scan
   - Deploy to staging
   - Production approval
   - Deploy to production

### **5.3 Verify Deployment**

```bash
# Check production
aws s3 ls s3://testcicdautomationbucket

# Test website URL
curl -I http://testcicdautomationbucket.s3-website-us-east-1.amazonaws.com
```

## 🔍 Step 6: Troubleshooting

### **Common Issues**

#### **Build Fails**
```bash
# Check Node.js version
node --version

# Clear npm cache
npm cache clean --force

# Reinstall dependencies
rm -rf node_modules package-lock.json
npm install
```

#### **AWS Credentials Error**
```bash
# Check credentials
aws sts get-caller-identity

# Reconfigure if needed
aws configure
```

#### **S3 Permission Denied**
```bash
# Check bucket policy
aws s3api get-bucket-policy --bucket your-bucket-name

# Check IAM user permissions
aws iam get-user
aws iam list-attached-user-policies --user-name cicd-deployment-user
```

#### **CloudFront Invalidation Fails**
```bash
# Check distribution status
aws cloudfront get-distribution --id your-distribution-id

# Check invalidation permissions
aws iam simulate-principal-policy \
    --policy-source-arn arn:aws:iam::your-account:user/cicd-deployment-user \
    --action-names cloudfront:CreateInvalidation \
    --resource-arns arn:aws:cloudfront::your-account:distribution/your-distribution-id
```

## 📊 Step 7: Monitor and Optimize

### **7.1 CloudWatch Metrics**

- S3 bucket metrics
- CloudFront distribution metrics
- Custom application metrics

### **7.2 Cost Optimization**

- Use CloudFront price class "North America and Europe only"
- Enable S3 lifecycle policies
- Monitor data transfer costs

### **7.3 Performance Optimization**

- Configure CloudFront cache policies
- Enable compression
- Use appropriate TTL values

## 🎉 Success!

Your React application is now:
- ✅ Automatically deployed to AWS S3
- ✅ Served through CloudFront CDN
- ✅ Integrated with CI/CD pipeline
- ✅ Secure with proper IAM permissions
- ✅ Cost-optimized for production use

## 📚 Next Steps

1. **Custom Domain**: Set up Route 53 and SSL certificates
2. **Monitoring**: Configure CloudWatch alarms
3. **Backup**: Set up S3 versioning and lifecycle policies
4. **Security**: Enable AWS WAF and Shield
5. **Analytics**: Set up CloudFront access logs

## 🆘 Support

If you encounter issues:

1. Check the troubleshooting section above
2. Review AWS CloudTrail for API errors
3. Check GitHub Actions logs
4. Verify all secrets are correctly set
5. Test deployment script locally first

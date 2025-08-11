# 🚀 AWS Deployment Guide

This guide covers deploying your React application to AWS using S3 + CloudFront for optimal performance and cost-effectiveness.

## 📋 Prerequisites

- [AWS Account](https://aws.amazon.com/account/) with billing enabled
- [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) installed and configured
- Node.js 18+ and npm installed
- Git repository with your React application

## 🎯 Deployment Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   GitHub        │───▶│   AWS S3        │───▶│   CloudFront    │
│   Actions       │    │   Bucket        │    │   CDN           │
│                 │    │                 │    │                 │
│ • Build         │    │ • Static files  │    │ • Global CDN    │
│ • Test          │    │ • Website       │    │ • SSL/TLS       │
│ • Deploy        │    │ • Hosting       │    │ • Performance   │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

## 🚀 Quick Start

### 1. **Configure AWS Credentials**

```bash
# Install AWS CLI
# Windows: Download from AWS website
# macOS: brew install awscli
# Linux: pip install awscli

# Configure credentials
aws configure

# Enter your:
# - AWS Access Key ID
# - AWS Secret Access Key
# - Default region (e.g., us-east-1)
# - Default output format (json)
```

### 2. **Create S3 Buckets**

```bash
# Create production bucket
aws s3 mb s3://testcicdautomationbucket --region us-east-1

# Enable static website hosting
aws s3 website s3://testcicdautomationbucket \
    --index-document index.html \
    --error-document index.html
```

### 3. **Configure Bucket Policies**

Create `s3-bucket-policy.json`:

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

Apply policies:

```bash
aws s3api put-bucket-policy \
    --bucket testcicdautomationbucket \
    --policy file://s3-bucket-policy.json
```

### 4. **Set Up CloudFront (Optional but Recommended)**

1. Go to [AWS CloudFront Console](https://console.aws.amazon.com/cloudfront/)
2. Create distribution
3. Origin: Your S3 bucket
4. Default root object: `index.html`
5. Error pages: Redirect 404 to `/index.html`
6. Price class: Use only North America and Europe (cheaper)

### 5. **Configure Environment Variables**

Copy the example configuration:

```bash
cp aws-deployment-config.env.example .env.aws
```

Edit `.env.aws` with your actual values:

```bash
AWS_REGION=us-east-1
PRODUCTION_BUCKET=testcicdautomationbucket
PRODUCTION_DISTRIBUTION_ID=your-production-cloudfront-distribution-id
```

### 6. **Deploy Your Application**

```bash
# Deploy to production
npm run deploy:aws:production

# Or use the script directly
./scripts/deploy-aws.sh production
```

## 🔧 Advanced Configuration

### **Custom Domain Setup**

1. **Register Domain** (Route 53 or external)
2. **Request SSL Certificate** in AWS Certificate Manager
3. **Update CloudFront** with custom domain and certificate
4. **Configure DNS** to point to CloudFront distribution

### **Environment-Specific Deployments**

```bash
# Set environment variables
export PRODUCTION_BUCKET=testcicdautomationbucket
export AWS_REGION=us-west-2

# Deploy
npm run deploy:aws:production
```

### **CI/CD Integration**

The deployment script is already integrated into your GitHub Actions workflow. It will:

1. Build the application
2. Deploy to S3
3. Invalidate CloudFront cache
4. Send Teams notifications

## 📊 Cost Optimization

### **S3 Costs**
- **Storage**: ~$0.023 per GB/month
- **Requests**: ~$0.0004 per 1,000 GET requests
- **Data Transfer**: Free for CloudFront origin

### **CloudFront Costs**
- **Data Transfer**: ~$0.085 per GB (first 10TB)
- **Requests**: ~$0.0075 per 10,000 requests
- **Price Class**: Use "Use Only North America and Europe" for 50% savings

### **Estimated Monthly Costs**
- **Low traffic** (<1GB/month): $1-5
- **Medium traffic** (10GB/month): $5-15
- **High traffic** (100GB/month): $15-50

## 🛡️ Security Best Practices

### **IAM Permissions**
Create a dedicated IAM user with minimal permissions:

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
                "s3:ListBucket"
            ],
            "Resource": [
                "arn:aws:s3:::your-bucket-name",
                "arn:aws:s3:::your-bucket-name/*"
            ]
        },
        {
            "Effect": "Allow",
            "Action": [
                "cloudfront:CreateInvalidation"
            ],
            "Resource": "*"
        }
    ]
}
```

### **Bucket Security**
- Enable versioning for rollback capability
- Configure lifecycle policies to delete old versions
- Enable server-side encryption
- Block public access (except through CloudFront)

## 🔍 Monitoring and Troubleshooting

### **CloudWatch Metrics**
- S3 bucket metrics
- CloudFront distribution metrics
- Custom application metrics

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

#### **Deployment Fails**
```bash
# Check AWS credentials
aws sts get-caller-identity

# Check bucket permissions
aws s3 ls s3://your-bucket-name

# Check CloudFront distribution
aws cloudfront get-distribution --id your-distribution-id
```

#### **Website Not Loading**
```bash
# Check bucket website configuration
aws s3api get-bucket-website --bucket your-bucket-name

# Check bucket policy
aws s3api get-bucket-policy --bucket your-bucket-name

# Test CloudFront distribution
curl -I https://your-cloudfront-domain.com
```

## 📚 Additional Resources

- [AWS S3 Static Website Hosting](https://docs.aws.amazon.com/AmazonS3/latest/userguide/WebsiteHosting.html)
- [AWS CloudFront Developer Guide](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/)
- [AWS CLI Command Reference](https://docs.aws.amazon.com/cli/latest/reference/)
- [React Deployment Best Practices](https://create-react-app.dev/docs/deployment/)

## 🆘 Support

If you encounter issues:

1. Check the troubleshooting section above
2. Review AWS CloudTrail for API errors
3. Check GitHub Actions logs
4. Verify environment variables and configuration
5. Test deployment script locally first

## 🎉 Success!

Once deployed, your React application will be:
- **Fast**: Served from CloudFront's global CDN
- **Secure**: HTTPS enabled with SSL certificates
- **Scalable**: Handles traffic spikes automatically
- **Cost-effective**: Pay only for what you use
- **Reliable**: 99.9% uptime SLA with CloudFront

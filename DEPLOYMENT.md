# 🚀 Deployment Guide

This guide covers deployment options for your CI/CD React application.

## 📋 Prerequisites

- Node.js 18+ installed
- Git repository set up
- GitHub Actions enabled
- Deployment platform account (choose one)

## 🎯 Deployment Options

### 1. GitHub Pages (Easiest)

**Best for**: Personal projects, documentation sites, simple portfolios

**Setup**:
1. Go to your GitHub repository → Settings → Pages
2. Select "Deploy from a branch"
3. Choose `gh-pages` branch
4. Save

**Deploy**:
```bash
npm run deploy:staging    # Deploy to staging
npm run deploy:production # Deploy to production
```

**Pros**: Free, easy setup, integrated with GitHub
**Cons**: Limited features, slower builds

---

### 2. Netlify (Recommended)

**Best for**: Production applications, team projects, custom domains

**Setup**:
1. Sign up at [netlify.com](https://netlify.com)
2. Connect your GitHub repository
3. Build command: `npm run build`
4. Publish directory: `build`
5. Deploy!

**Configuration**: `netlify.toml` (already included)

**Deploy**: Automatic on every push to main/develop

**Pros**: Free tier, fast builds, custom domains, forms, functions
**Cons**: Limited free tier features

---

### 3. Vercel (Best for React)

**Best for**: React applications, Next.js, modern web apps

**Setup**:
1. Sign up at [vercel.com](https://vercel.com)
2. Import your GitHub repository
3. Framework preset: Create React App
4. Deploy!

**Configuration**: `vercel.json` (already included)

**Deploy**: Automatic on every push

**Pros**: Optimized for React, fast builds, edge functions, analytics
**Cons**: Limited free tier

---

### 4. AWS S3 + CloudFront (Enterprise)

**Best for**: Enterprise applications, custom infrastructure, cost optimization

**Setup**:
1. Create S3 bucket for static website hosting
2. Configure CloudFront distribution
3. Update `scripts/deploy-aws.sh` with your bucket names
4. Configure AWS credentials

**Deploy**:
```bash
npm run deploy:aws:staging    # Deploy to staging
npm run deploy:aws:production # Deploy to production
```

**Pros**: Full control, cost-effective at scale, enterprise features
**Cons**: Complex setup, requires AWS knowledge

---

## 🔧 Configuration

### Environment Variables

Create `.env` files for different environments:

```bash
# .env.staging
REACT_APP_API_URL=https://staging-api.example.com
REACT_APP_ENV=staging

# .env.production
REACT_APP_API_URL=https://api.example.com
REACT_APP_ENV=production
```

### Custom Domains

**Netlify**:
1. Go to Domain management
2. Add custom domain
3. Update DNS records

**Vercel**:
1. Go to Domains
2. Add custom domain
3. Update DNS records

**AWS**:
1. Request SSL certificate in ACM
2. Update CloudFront distribution
3. Update DNS records

---

## 🚀 CI/CD Integration

### GitHub Actions

The workflow automatically:
- Runs tests on every push
- Builds the application
- Deploys to staging (develop branch)
- Deploys to production (releases)

### Manual Deployment

```bash
# Build locally
npm run build

# Deploy to staging
npm run deploy:staging

# Deploy to production
npm run deploy:production
```

---

## 📊 Monitoring

### Health Checks

Add health check endpoints to your app:

```typescript
// src/utils/health.ts
export const healthCheck = () => {
  return {
    status: 'healthy',
    timestamp: new Date().toISOString(),
    version: process.env.REACT_APP_VERSION || '1.0.0'
  };
};
```

### Analytics

- **Google Analytics**: Add tracking code to `public/index.html`
- **Netlify Analytics**: Built-in with paid plans
- **Vercel Analytics**: Built-in with paid plans

---

## 🔒 Security

### Environment Variables

- Never commit `.env` files
- Use GitHub Secrets for sensitive data
- Rotate API keys regularly

### HTTPS

- All platforms provide HTTPS by default
- Force HTTPS redirects
- Use secure cookies

---

## 🐛 Troubleshooting

### Common Issues

1. **Build Failures**
   ```bash
   # Clear cache
   rm -rf node_modules package-lock.json
   npm install
   npm run build
   ```

2. **Deployment Failures**
   - Check build logs
   - Verify environment variables
   - Check platform-specific logs

3. **404 Errors**
   - Ensure SPA routing is configured
   - Check redirect rules
   - Verify build output

### Debug Commands

```bash
# Test build locally
npm run build
npm run preview

# Check bundle size
npx webpack-bundle-analyzer build/static/js/*.js

# Run tests
npm test
npm run e2e
```

---

## 📚 Resources

- [GitHub Pages Documentation](https://pages.github.com/)
- [Netlify Documentation](https://docs.netlify.com/)
- [Vercel Documentation](https://vercel.com/docs)
- [AWS S3 Static Website Hosting](https://docs.aws.amazon.com/AmazonS3/latest/userguide/WebsiteHosting.html)

---

## 🆘 Support

For deployment issues:
1. Check platform-specific documentation
2. Review build logs
3. Check environment configuration
4. Create an issue in the repository

**Happy Deploying! 🚀**

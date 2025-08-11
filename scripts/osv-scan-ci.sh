#!/bin/bash

# OSV Vulnerability Scanner Script for CI/CD (GitHub Actions)
# This script is specifically designed for CI/CD pipelines
# Usage: ./scripts/osv-scan-ci.sh

set -e

# Colors for GitHub Actions output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
ORANGE='\033[0;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Emojis for visual appeal
CRITICAL_EMOJI="🔴"
HIGH_EMOJI="🟠"
MEDIUM_EMOJI="🟡"
LOW_EMOJI="🔵"
PASS_EMOJI="🟢"
FAIL_EMOJI="❌"
WARN_EMOJI="⚠️"
INFO_EMOJI="ℹ️"
SCAN_EMOJI="🔍"
SUMMARY_EMOJI="📊"
DETAILS_EMOJI="📋"
SUCCESS_EMOJI="🎉"

echo -e "${SCAN_EMOJI} ${CYAN}Running OSV vulnerability scan in CI/CD pipeline...${NC}"

# Check if OSV scanner is installed
if ! command -v osv-scanner &> /dev/null; then
    echo -e "${RED}❌ OSV Scanner not found. Installing...${NC}"
    
    # Install OSV scanner for Linux (GitHub Actions runs on Linux)
    if [[ "$(uname -m)" == "x86_64" ]]; then
        OSV_URL="https://github.com/google/osv-scanner/releases/latest/download/osv-scanner_linux_amd64"
    elif [[ "$(uname -m)" == "aarch64" ]]; then
        OSV_URL="https://github.com/google/osv-scanner/releases/latest/download/osv-scanner_linux_arm64"
    else
        echo -e "${RED}❌ Unsupported architecture: $(uname -m)${NC}"
        exit 1
    fi
    
    echo -e "${YELLOW}Downloading OSV Scanner...${NC}"
    curl -L "$OSV_URL" -o osv-scanner
    chmod +x osv-scanner
    sudo mv osv-scanner /usr/local/bin/
    echo -e "${GREEN}✅ OSV Scanner installed successfully${NC}"
fi

# Run OSV scan
echo -e "${CYAN}🔍 Scanning for vulnerabilities...${NC}"
osv-scanner --format=json --output=osv-results.json . || {
    echo -e "${YELLOW}⚠️  OSV scan completed with warnings or errors${NC}"
}

# Check if results file exists and has vulnerabilities
if [[ -f "osv-results.json" ]]; then
    echo -e "${SUMMARY_EMOJI} ${CYAN}OSV Scan Results Summary:${NC}"
    echo -e "${CYAN}=============================${NC}"
    
    # Count vulnerabilities by severity
    CRITICAL=$(jq -r '.vulns[] | select(.severity == "CRITICAL") | .id' osv-results.json 2>/dev/null | wc -l || echo "0")
    HIGH=$(jq -r '.vulns[] | select(.severity == "HIGH") | .id' osv-results.json 2>/dev/null | wc -l || echo "0")
    MEDIUM=$(jq -r '.vulns[] | select(.severity == "MEDIUM") | .id' osv-results.json 2>/dev/null | wc -l || echo "0")
    LOW=$(jq -r '.vulns[] | select(.severity == "LOW") | .id' osv-results.json 2>/dev/null | wc -l || echo "0")
    
    # Create ASCII table with color coding
    echo ""
    echo "┌─────────────┬─────────┬─────────────┐"
    echo "│ Severity    │ Count   │ Status      │"
    echo "├─────────────┼─────────┼─────────────┤"
    
    if [[ "$CRITICAL" -gt 0 ]]; then
        echo -e "│ ${CRITICAL_EMOJI} CRITICAL │ ${CRITICAL}     │ ${FAIL_EMOJI} FAIL      │"
    else
        echo -e "│ ${PASS_EMOJI} CRITICAL │ 0       │ ${PASS_EMOJI} PASS      │"
    fi
    
    if [[ "$HIGH" -gt 0 ]]; then
        echo -e "│ ${HIGH_EMOJI} HIGH     │ ${HIGH}       │ ${WARN_EMOJI} WARN      │"
    else
        echo -e "│ ${PASS_EMOJI} HIGH     │ 0         │ ${PASS_EMOJI} PASS      │"
    fi
    
    if [[ "$MEDIUM" -gt 0 ]]; then
        echo -e "│ ${MEDIUM_EMOJI} MEDIUM   │ ${MEDIUM}       │ ${INFO_EMOJI} INFO      │"
    else
        echo -e "│ ${PASS_EMOJI} MEDIUM   │ 0         │ ${PASS_EMOJI} PASS      │"
    fi
    
    if [[ "$LOW" -gt 0 ]]; then
        echo -e "│ ${LOW_EMOJI} LOW      │ ${LOW}        │ ${INFO_EMOJI} INFO      │"
    else
        echo -e "│ ${PASS_EMOJI} LOW      │ 0          │ ${PASS_EMOJI} PASS      │"
    fi
    
    echo "└─────────────┴─────────┴─────────────┘"
    
    # Create detailed summary file
    {
        echo "OSV Vulnerability Scan Results"
        echo "=============================="
        echo "Scan Date: $(date)"
        echo "Scan Directory: ."
        echo "CI/CD Pipeline: GitHub Actions"
        echo ""
        echo "Summary:"
        echo "--------"
        echo "Critical: $CRITICAL"
        echo "High: $HIGH"
        echo "Medium: $MEDIUM"
        echo "Low: $LOW"
        echo ""
    } > osv-summary.txt
    
    # Set GitHub Actions outputs for conditional logic
    echo "critical_count=$CRITICAL" >> $GITHUB_OUTPUT
    echo "high_count=$HIGH" >> $GITHUB_OUTPUT
    echo "medium_count=$MEDIUM" >> $GITHUB_OUTPUT
    echo "low_count=$LOW" >> $GITHUB_OUTPUT
    
    # Fail pipeline if critical vulnerabilities found
    if [[ "$CRITICAL" -gt 0 ]]; then
        echo -e "${RED}${FAIL_EMOJI} CRITICAL vulnerabilities found! Pipeline will fail.${NC}"
        echo -e "${RED}🔍 Review the detailed results in osv-results.json${NC}"
        
        # Add critical vulnerabilities to summary
        echo "" >> osv-summary.txt
        echo "CRITICAL VULNERABILITIES FOUND:" >> osv-summary.txt
        echo "===============================" >> osv-summary.txt
        jq -r '.vulns[] | select(.severity == "CRITICAL") | "ID: \(.id)\nPackage: \(.package.name)\nSummary: \(.summary)\nModified: \(.modified)\n---"' osv-results.json >> osv-summary.txt 2>/dev/null || echo "No detailed information available" >> osv-summary.txt
        
        exit 1
    fi
    
    # Show detailed results if any vulnerabilities found
    if [[ "$CRITICAL" -gt 0 || "$HIGH" -gt 0 || "$MEDIUM" -gt 0 || "$LOW" -gt 0 ]]; then
        echo ""
        echo -e "${DETAILS_EMOJI} ${CYAN}Detailed Vulnerability Information:${NC}"
        echo -e "${CYAN}=====================================${NC}"
        
        # Add detailed information to summary file
        echo "" >> osv-summary.txt
        echo "Detailed Vulnerability Information:" >> osv-summary.txt
        echo "==================================" >> osv-summary.txt
        
        # Extract and format detailed information
        jq -r '.vulns[] | "ID: \(.id)\nPackage: \(.package.name)\nSeverity: \(.severity)\nSummary: \(.summary)\nModified: \(.modified)\n---"' osv-results.json >> osv-summary.txt 2>/dev/null || echo "No detailed information available" >> osv-summary.txt
        
        echo -e "${CYAN}📁 Full results saved to: osv-results.json${NC}"
        echo -e "${CYAN}📋 Summary saved to: osv-summary.txt${NC}"
        
        # Show recommendations
        echo ""
        echo -e "${YELLOW}💡 Recommendations:${NC}"
        if [[ "$CRITICAL" -gt 0 ]]; then
            echo -e "${RED}  • IMMEDIATE ACTION REQUIRED: Update packages with critical vulnerabilities${NC}"
        fi
        if [[ "$HIGH" -gt 0 ]]; then
            echo -e "${ORANGE}  • HIGH PRIORITY: Update packages with high-risk vulnerabilities${NC}"
        fi
        if [[ "$MEDIUM" -gt 0 ]]; then
            echo -e "${YELLOW}  • MEDIUM PRIORITY: Consider updating packages with medium-risk vulnerabilities${NC}"
        fi
        if [[ "$LOW" -gt 0 ]]; then
            echo -e "${BLUE}  • LOW PRIORITY: Monitor packages with low-risk vulnerabilities${NC}"
        fi
    else
        echo -e "${GREEN}${SUCCESS_EMOJI} No vulnerabilities found! All packages are secure.${NC}"
    fi
    
else
    echo -e "${YELLOW}📁 No OSV results file generated. Check if scan completed successfully.${NC}"
    echo "critical_count=0" >> $GITHUB_OUTPUT
    echo "high_count=0" >> $GITHUB_OUTPUT
    echo "medium_count=0" >> $GITHUB_OUTPUT
    echo "low_count=0" >> $GITHUB_OUTPUT
fi

echo -e "${GREEN}✅ OSV vulnerability scan completed${NC}"

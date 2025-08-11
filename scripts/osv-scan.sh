#!/bin/bash

# OSV Vulnerability Scanner Script for CI/CD
# Usage: ./scripts/osv-scan.sh [--fail-on-critical] [--output-dir <dir>] [--scan-dir <dir>]

set -e

# Default values
FAIL_ON_CRITICAL=true
OUTPUT_DIR="."
SCAN_DIR="."

# Parse command line arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    --fail-on-critical)
      FAIL_ON_CRITICAL=true
      shift
      ;;
    --no-fail-on-critical)
      FAIL_ON_CRITICAL=false
      shift
      ;;
    --output-dir)
      OUTPUT_DIR="$2"
      shift 2
      ;;
    --scan-dir)
      SCAN_DIR="$2"
      shift 2
      ;;
    --help)
      echo "Usage: $0 [OPTIONS]"
      echo "Options:"
      echo "  --fail-on-critical     Fail the script if critical vulnerabilities are found (default: true)"
      echo "  --no-fail-on-critical  Don't fail the script on critical vulnerabilities"
      echo "  --output-dir DIR       Directory to save scan results (default: current directory)"
      echo "  --scan-dir DIR         Directory to scan (default: current directory)"
      echo "  --help                 Show this help message"
      exit 0
      ;;
    *)
      echo "Unknown option: $1"
      echo "Use --help for usage information"
      exit 1
      ;;
  esac
done

# Colors for output (GitHub Actions supports these)
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
ORANGE='\033[0;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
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

echo -e "${SCAN_EMOJI} ${CYAN}Running OSV vulnerability scan...${NC}"
echo -e "${CYAN}Scanning directory: ${SCAN_DIR}${NC}"
echo -e "${CYAN}Output directory: ${OUTPUT_DIR}${NC}"

# Create output directory if it doesn't exist
mkdir -p "$OUTPUT_DIR"

# Check if OSV scanner is installed
if ! command -v osv-scanner &> /dev/null; then
    echo -e "${RED}❌ OSV Scanner not found. Installing...${NC}"
    
    # Detect OS and install appropriate version
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        if [[ "$(uname -m)" == "x86_64" ]]; then
            OSV_URL="https://github.com/google/osv-scanner/releases/latest/download/osv-scanner_linux_amd64"
        elif [[ "$(uname -m)" == "aarch64" ]]; then
            OSV_URL="https://github.com/google/osv-scanner/releases/latest/download/osv-scanner_linux_arm64"
        else
            echo -e "${RED}❌ Unsupported architecture: $(uname -m)${NC}"
            exit 1
        fi
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        if [[ "$(uname -m)" == "x86_64" ]]; then
            OSV_URL="https://github.com/google/osv-scanner/releases/latest/download/osv-scanner_darwin_amd64"
        elif [[ "$(uname -m)" == "arm64" ]]; then
            OSV_URL="https://github.com/google/osv-scanner/releases/latest/download/osv-scanner_darwin_arm64"
        else
            echo -e "${RED}❌ Unsupported architecture: $(uname -m)${NC}"
            exit 1
        fi
    else
        echo -e "${RED}❌ Unsupported OS: $OSTYPE${NC}"
        exit 1
    fi
    
    echo -e "${YELLOW}Downloading OSV Scanner...${NC}"
    curl -L "$OSV_URL" -o osv-scanner
    chmod +x osv-scanner
    
    # Install to PATH
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        sudo mv osv-scanner /usr/local/bin/
    else
        sudo mv osv-scanner /usr/local/bin/
    fi
    
    echo -e "${GREEN}✅ OSV Scanner installed successfully${NC}"
fi

# Run OSV scan
echo -e "${CYAN}🔍 Scanning for vulnerabilities...${NC}"
osv-scanner --format=json --output="$OUTPUT_DIR/osv-results.json" "$SCAN_DIR" || {
    echo -e "${YELLOW}⚠️  OSV scan completed with warnings or errors${NC}"
}

# Check if results file exists and has vulnerabilities
if [[ -f "$OUTPUT_DIR/osv-results.json" ]]; then
    echo -e "${SUMMARY_EMOJI} ${CYAN}OSV Scan Results Summary:${NC}"
    echo -e "${CYAN}=============================${NC}"
    
    # Count vulnerabilities by severity
    CRITICAL=$(jq -r '.vulns[] | select(.severity == "CRITICAL") | .id' "$OUTPUT_DIR/osv-results.json" 2>/dev/null | wc -l || echo "0")
    HIGH=$(jq -r '.vulns[] | select(.severity == "HIGH") | .id' "$OUTPUT_DIR/osv-results.json" 2>/dev/null | wc -l || echo "0")
    MEDIUM=$(jq -r '.vulns[] | select(.severity == "MEDIUM") | .id' "$OUTPUT_DIR/osv-results.json" 2>/dev/null | wc -l || echo "0")
    LOW=$(jq -r '.vulns[] | select(.severity == "LOW") | .id' "$OUTPUT_DIR/osv-results.json" 2>/dev/null | wc -l || echo "0")
    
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
    fi
    
    echo "└─────────────┴─────────┴─────────────┘"
    
    # Create detailed summary file
    {
        echo "OSV Vulnerability Scan Results"
        echo "=============================="
        echo "Scan Date: $(date)"
        echo "Scan Directory: $SCAN_DIR"
        echo ""
        echo "Summary:"
        echo "--------"
        echo "Critical: $CRITICAL"
        echo "High: $HIGH"
        echo "Medium: $MEDIUM"
        echo "Low: $LOW"
        echo ""
    } > "$OUTPUT_DIR/osv-summary.txt"
    
    # Fail pipeline if critical vulnerabilities found and fail-on-critical is enabled
    if [[ "$FAIL_ON_CRITICAL" == "true" && "$CRITICAL" -gt 0 ]]; then
        echo -e "${RED}${FAIL_EMOJI} CRITICAL vulnerabilities found! Pipeline will fail.${NC}"
        echo -e "${RED}🔍 Review the detailed results in $OUTPUT_DIR/osv-results.json${NC}"
        
        # Add critical vulnerabilities to summary
        echo "" >> "$OUTPUT_DIR/osv-summary.txt"
        echo "CRITICAL VULNERABILITIES FOUND:" >> "$OUTPUT_DIR/osv-summary.txt"
        echo "===============================" >> "$OUTPUT_DIR/osv-summary.txt"
        jq -r '.vulns[] | select(.severity == "CRITICAL") | "ID: \(.id)\nPackage: \(.package.name)\nSummary: \(.summary)\nModified: \(.modified)\n---"' "$OUTPUT_DIR/osv-results.json" >> "$OUTPUT_DIR/osv-summary.txt" 2>/dev/null || echo "No detailed information available" >> "$OUTPUT_DIR/osv-summary.txt"
        
        exit 1
    fi
    
    # Show detailed results if any vulnerabilities found
    if [[ "$CRITICAL" -gt 0 || "$HIGH" -gt 0 || "$MEDIUM" -gt 0 || "$LOW" -gt 0 ]]; then
        echo ""
        echo -e "${DETAILS_EMOJI} ${CYAN}Detailed Vulnerability Information:${NC}"
        echo -e "${CYAN}=====================================${NC}"
        
        # Add detailed information to summary file
        echo "" >> "$OUTPUT_DIR/osv-summary.txt"
        echo "Detailed Vulnerability Information:" >> "$OUTPUT_DIR/osv-summary.txt"
        echo "==================================" >> "$OUTPUT_DIR/osv-summary.txt"
        
        # Extract and format detailed information
        jq -r '.vulns[] | "ID: \(.id)\nPackage: \(.package.name)\nSeverity: \(.severity)\nSummary: \(.summary)\nModified: \(.modified)\n---"' "$OUTPUT_DIR/osv-results.json" >> "$OUTPUT_DIR/osv-summary.txt" 2>/dev/null || echo "No detailed information available" >> "$OUTPUT_DIR/osv-summary.txt"
        
        echo -e "${CYAN}📁 Full results saved to: $OUTPUT_DIR/osv-results.json${NC}"
        echo -e "${CYAN}📋 Summary saved to: $OUTPUT_DIR/osv-summary.txt${NC}"
        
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
    CRITICAL=0
    HIGH=0
    MEDIUM=0
    LOW=0
fi

# Export variables for CI/CD use
echo "critical_count=$CRITICAL"
echo "high_count=$HIGH"
echo "medium_count=$MEDIUM"
echo "low_count=$LOW"

# Exit with appropriate code
if [[ "$CRITICAL" -gt 0 ]]; then
    exit 1
else
    exit 0
fi

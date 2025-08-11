#!/bin/bash

# Microsoft Teams Notification Script for CI/CD
# Usage: ./scripts/teams-notify.sh [OPTIONS]
# 
# Options:
#   --webhook-url URL     Teams webhook URL
#   --title "TITLE"       Notification title
#   --message "MESSAGE"   Notification message
#   --color COLOR         Color for the notification (good, warning, danger)
#   --job-name NAME       Job name for context
#   --status STATUS       Job status (success, failure, running)
#   --environment ENV     Environment (staging, production)
#   --branch BRANCH       Git branch
#   --commit SHA          Git commit SHA
#   --author AUTHOR       Git commit author
#   --duration DURATION   Job duration in seconds
#   --help               Show this help message

set -e

# Default values
WEBHOOK_URL=""
TITLE=""
MESSAGE=""
COLOR="good"
JOB_NAME=""
STATUS=""
ENVIRONMENT=""
BRANCH=""
COMMIT_SHA=""
AUTHOR=""
DURATION=""
GITHUB_SERVER_URL="${GITHUB_SERVER_URL:-https://github.com}"
GITHUB_REPOSITORY="${GITHUB_REPOSITORY:-}"
GITHUB_RUN_ID="${GITHUB_RUN_ID:-}"
GITHUB_RUN_NUMBER="${GITHUB_RUN_NUMBER:-}"
GITHUB_SHA="${GITHUB_SHA:-}"
GITHUB_REF_NAME="${GITHUB_REF_NAME:-}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Emojis for visual appeal
SUCCESS_EMOJI="✅"
FAILURE_EMOJI="❌"
WARNING_EMOJI="⚠️"
INFO_EMOJI="ℹ️"
RUNNING_EMOJI="🔄"
DEPLOY_EMOJI="🚀"
SECURITY_EMOJI="🛡️"
TEST_EMOJI="🧪"
BUILD_EMOJI="🔨"

# Parse command line arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    --webhook-url)
      WEBHOOK_URL="$2"
      shift 2
      ;;
    --title)
      TITLE="$2"
      shift 2
      ;;
    --message)
      MESSAGE="$2"
      shift 2
      ;;
    --color)
      COLOR="$2"
      shift 2
      ;;
    --job-name)
      JOB_NAME="$2"
      shift 2
      ;;
    --status)
      STATUS="$2"
      shift 2
      ;;
    --environment)
      ENVIRONMENT="$2"
      shift 2
      ;;
    --branch)
      BRANCH="$2"
      shift 2
      ;;
    --commit)
      COMMIT_SHA="$2"
      shift 2
      ;;
    --author)
      AUTHOR="$2"
      shift 2
      ;;
    --duration)
      DURATION="$2"
      shift 2
      ;;
    --help)
      echo "Usage: $0 [OPTIONS]"
      echo "Options:"
      echo "  --webhook-url URL     Teams webhook URL"
      echo "  --title \"TITLE\"       Notification title"
      echo "  --message \"MESSAGE\"   Notification message"
      echo "  --color COLOR         Color for the notification (good, warning, danger)"
      echo "  --job-name NAME       Job name for context"
      echo "  --status STATUS       Job status (success, failure, running)"
      echo "  --environment ENV     Environment (staging, production)"
      echo "  --branch BRANCH       Git branch"
      echo "  --commit SHA          Git commit SHA"
      echo " --author AUTHOR       Git commit author"
      echo "  --duration DURATION   Job duration in seconds"
      echo "  --help                Show this help message"
      exit 0
      ;;
    *)
      echo "Unknown option: $1"
      echo "Use --help for usage information"
      exit 1
      ;;
  esac
done

# Function to get status emoji
get_status_emoji() {
    local status="$1"
    case "$status" in
        "success")
            echo "$SUCCESS_EMOJI"
            ;;
        "failure")
            echo "$FAILURE_EMOJI"
            ;;
        "running")
            echo "$RUNNING_EMOJI"
            ;;
        "cancelled")
            echo "$WARNING_EMOJI"
            ;;
        *)
            echo "$INFO_EMOJI"
            ;;
    esac
}

# Function to get job emoji
get_job_emoji() {
    local job_name="$1"
    case "$job_name" in
        *"deploy"*)
            echo "$DEPLOY_EMOJI"
            ;;
        *"security"*|*"osv"*)
            echo "$SECURITY_EMOJI"
            ;;
        *"test"*)
            echo "$TEST_EMOJI"
            ;;
        *"build"*)
            echo "$BUILD_EMOJI"
            ;;
        *)
            echo "$INFO_EMOJI"
            ;;
    esac
}

# Function to get color for Teams
get_teams_color() {
    local status="$1"
    case "$status" in
        "success")
            echo "00FF00"  # Green
            ;;
        "failure")
            echo "FF0000"  # Red
            ;;
        "running")
            echo "0000FF"  # Blue
            ;;
        "cancelled")
            echo "FFFF00"  # Yellow
            ;;
        *)
            echo "808080"  # Gray
            ;;
    esac
}

# Function to format duration
format_duration() {
    local seconds="$1"
    if [[ -z "$seconds" ]]; then
        echo ""
        return
    fi
    
    local hours=$((seconds / 3600))
    local minutes=$(( (seconds % 3600) / 60 ))
    local secs=$((seconds % 60))
    
    if [[ $hours -gt 0 ]]; then
        echo "${hours}h ${minutes}m ${secs}s"
    elif [[ $minutes -gt 0 ]]; then
        echo "${minutes}m ${secs}s"
    else
        echo "${secs}s"
    fi
}

# Function to create Teams message
create_teams_message() {
    local status_emoji=$(get_status_emoji "$STATUS")
    local job_emoji=$(get_job_emoji "$JOB_NAME")
    local color=$(get_teams_color "$STATUS")
    local duration_formatted=$(format_duration "$DURATION")
    
    # Set default values if not provided
    [[ -z "$BRANCH" ]] && BRANCH="$GITHUB_REF_NAME"
    [[ -z "$COMMIT_SHA" ]] && COMMIT_SHA="$GITHUB_SHA"
    [[ -z "$ENVIRONMENT" ]] && ENVIRONMENT="development"
    
    # Create commit link
    local commit_link=""
    if [[ -n "$COMMIT_SHA" && -n "$GITHUB_REPOSITORY" ]]; then
        commit_link="$GITHUB_SERVER_URL/$GITHUB_REPOSITORY/commit/$COMMIT_SHA"
    fi
    
    # Create run link
    local run_link=""
    if [[ -n "$GITHUB_REPOSITORY" && -n "$GITHUB_RUN_ID" ]]; then
        run_link="$GITHUB_SERVER_URL/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID"
    fi
    
    # Create the Teams message JSON
    cat << EOF
{
    "@type": "MessageCard",
    "@context": "http://schema.org/extensions",
    "themeColor": "$color",
    "summary": "$TITLE",
    "sections": [
        {
            "activityTitle": "$status_emoji $TITLE",
            "activitySubtitle": "$job_emoji $JOB_NAME",
            "activityImage": "https://github.githubassets.com/images/modules/logos_page/GitHub-Mark.png",
            "facts": [
                {
                    "name": "Status",
                    "value": "$status_emoji $STATUS"
                },
                {
                    "name": "Environment",
                    "value": "$ENVIRONMENT"
                },
                {
                    "name": "Branch",
                    "value": "$BRANCH"
                }
EOF

    # Add optional facts
    if [[ -n "$AUTHOR" ]]; then
        echo '                ,{
                    "name": "Author",
                    "value": "'$AUTHOR'"
                }'
    fi
    
    if [[ -n "$duration_formatted" ]]; then
        echo '                ,{
                    "name": "Duration",
                    "value": "'$duration_formatted'"
                }'
    fi
    
    if [[ -n "$COMMIT_SHA" ]]; then
        echo '                ,{
                    "name": "Commit",
                    "value": "'${COMMIT_SHA:0:8}'"
                }'
    fi

    cat << EOF
            ],
            "text": "$MESSAGE"
        }
    ]
EOF

    # Add potential actions
    if [[ -n "$run_link" || -n "$commit_link" ]]; then
        echo '    ,"potentialAction": ['
        
        if [[ -n "$run_link" ]]; then
            echo '        {
            "@type": "OpenUri",
            "name": "View Run",
            "targets": [
                {
                    "os": "default",
                    "uri": "'$run_link'"
                }
            ]
        }'
        fi
        
        if [[ -n "$commit_link" && -n "$run_link" ]]; then
            echo ','
        fi
        
        if [[ -n "$commit_link" ]]; then
            echo '        {
            "@type": "OpenUri",
            "name": "View Commit",
            "targets": [
                {
                    "os": "default",
                    "uri": "'$commit_link'"
                }
            ]
        }'
        fi
        
        echo '    ]'
    fi
    
    echo '}'
}

# Function to send Teams notification
send_teams_notification() {
    local message_json="$1"
    
    if [[ -z "$WEBHOOK_URL" ]]; then
        echo -e "${YELLOW}⚠️  No webhook URL provided. Skipping Teams notification.${NC}"
        echo -e "${CYAN}💡 Set TEAMS_WEBHOOK_URL environment variable or use --webhook-url${NC}"
        return 0
    fi
    
    echo -e "${CYAN}📤 Sending Teams notification...${NC}"
    
    # Send the notification
    local response=$(curl -s -w "%{http_code}" -X POST \
        -H "Content-Type: application/json" \
        -d "$message_json" \
        "$WEBHOOK_URL")
    
    local http_code="${response: -3}"
    local response_body="${response%???}"
    
    if [[ "$http_code" == "200" ]]; then
        echo -e "${GREEN}✅ Teams notification sent successfully!${NC}"
        return 0
    else
        echo -e "${RED}❌ Failed to send Teams notification. HTTP Code: $http_code${NC}"
        echo -e "${RED}Response: $response_body${NC}"
        return 1
    fi
}

# Main execution
main() {
    echo -e "${CYAN}🔔 Microsoft Teams Notification Script${NC}"
    echo -e "${CYAN}=====================================${NC}"
    
    # Validate required parameters
    if [[ -z "$TITLE" ]]; then
        echo -e "${RED}❌ Error: --title is required${NC}"
        exit 1
    fi
    
    if [[ -z "$MESSAGE" ]]; then
        echo -e "${RED}❌ Error: --message is required${NC}"
        exit 1
    fi
    
    if [[ -z "$JOB_NAME" ]]; then
        echo -e "${YELLOW}⚠️  Warning: --job-name not provided${NC}"
        JOB_NAME="Unknown Job"
    fi
    
    if [[ -z "$STATUS" ]]; then
        echo -e "${YELLOW}⚠️  Warning: --status not provided${NC}"
        STATUS="unknown"
    fi
    
    # Display notification details
    echo -e "${CYAN}📋 Notification Details:${NC}"
    echo -e "  Title: $TITLE"
    echo -e "  Message: $MESSAGE"
    echo -e "  Job: $JOB_NAME"
    echo -e "  Status: $STATUS"
    echo -e "  Environment: $ENVIRONMENT"
    echo -e "  Branch: $BRANCH"
    echo -e "  Color: $COLOR"
    
    # Create and send the message
    local message_json=$(create_teams_message)
    send_teams_notification "$message_json"
    
    echo -e "${GREEN}✅ Notification script completed${NC}"
}

# Run main function
main "$@"

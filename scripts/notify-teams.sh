#!/bin/bash

# Simplified Teams Notification Script for CI/CD
# Usage: ./scripts/notify-teams.sh [TYPE] [JOB_NAME] [STATUS] [MESSAGE]
#
# Types:
#   job-start      - Job started notification
#   job-success    - Job completed successfully
#   job-failure    - Job failed
#   deploy-start   - Deployment started
#   deploy-success - Deployment completed successfully
#   deploy-failure - Deployment failed
#   security-alert - Security vulnerability found

set -e

# Get parameters
NOTIFICATION_TYPE="$1"
JOB_NAME="$2"
STATUS="$3"
MESSAGE="$4"

# Default values
WEBHOOK_URL="${TEAMS_WEBHOOK_URL:-}"
GITHUB_SERVER_URL="${GITHUB_SERVER_URL:-https://github.com}"
GITHUB_REPOSITORY="${GITHUB_REPOSITORY:-}"
GITHUB_RUN_ID="${GITHUB_RUN_ID:-}"
GITHUB_RUN_NUMBER="${GITHUB_RUN_NUMBER:-}"
GITHUB_SHA="${GITHUB_SHA:-}"
GITHUB_REF_NAME="${GITHUB_REF_NAME:-}"
GITHUB_ACTOR="${GITHUB_ACTOR:-}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Function to get notification details based on type
get_notification_details() {
    local type="$1"
    local job_name="$2"
    local status="$3"
    
    case "$type" in
        "job-start")
            echo "🔄 CI/CD Job Started|$job_name has started running|running|0000FF"
            ;;
        "job-success")
            echo "✅ CI/CD Job Success|$job_name completed successfully|success|00FF00"
            ;;
        "job-failure")
            echo "❌ CI/CD Job Failed|$job_name has failed|failure|FF0000"
            ;;
        "deploy-start")
            echo "🚀 Deployment Started|Deployment to $job_name environment has started|running|0000FF"
            ;;
        "deploy-success")
            echo "🎉 Deployment Success|Successfully deployed to $job_name environment|success|00FF00"
            ;;
        "deploy-failure")
            echo "💥 Deployment Failed|Failed to deploy to $job_name environment|failure|FF0000"
            ;;
        "security-alert")
            echo "🛡️ Security Alert|Security vulnerability detected in $job_name|failure|FF0000"
            ;;
        *)
            echo "ℹ️ CI/CD Notification|$job_name: $status|info|808080"
            ;;
    esac
}

# Function to create Teams message
create_teams_message() {
    local title="$1"
    local message="$2"
    local status="$3"
    local color="$4"
    local job_name="$5"
    
    # Create commit link
    local commit_link=""
    if [[ -n "$GITHUB_SHA" && -n "$GITHUB_REPOSITORY" ]]; then
        commit_link="$GITHUB_SERVER_URL/$GITHUB_REPOSITORY/commit/$GITHUB_SHA"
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
    "summary": "$title",
    "sections": [
        {
            "activityTitle": "$title",
            "activitySubtitle": "$job_name",
            "activityImage": "https://github.githubassets.com/images/modules/logos_page/GitHub-Mark.png",
            "facts": [
                {
                    "name": "Status",
                    "value": "$status"
                },
                {
                    "name": "Repository",
                    "value": "$GITHUB_REPOSITORY"
                },
                {
                    "name": "Branch",
                    "value": "$GITHUB_REF_NAME"
                },
                {
                    "name": "Run Number",
                    "value": "#$GITHUB_RUN_NUMBER"
                }
EOF

    # Add commit SHA if available
    if [[ -n "$GITHUB_SHA" ]]; then
        echo '                ,{
                    "name": "Commit",
                    "value": "'${GITHUB_SHA:0:8}'"
                }'
    fi

    # Add actor if available
    if [[ -n "$GITHUB_ACTOR" ]]; then
        echo '                ,{
                    "name": "Triggered By",
                    "value": "'$GITHUB_ACTOR'"
                }'
    fi

    cat << EOF
            ],
            "text": "$message"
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
        echo -e "${YELLOW}⚠️  No Teams webhook URL provided. Skipping notification.${NC}"
        echo -e "${CYAN}💡 Set TEAMS_WEBHOOK_URL environment variable${NC}"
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
    echo -e "${CYAN}🔔 Teams Notification Script${NC}"
    echo -e "${CYAN}===========================${NC}"
    
    # Validate parameters
    if [[ -z "$NOTIFICATION_TYPE" ]]; then
        echo -e "${RED}❌ Error: Notification type is required${NC}"
        echo "Usage: $0 [TYPE] [JOB_NAME] [STATUS] [MESSAGE]"
        echo "Types: job-start, job-success, job-failure, deploy-start, deploy-success, deploy-failure, security-alert"
        exit 1
    fi
    
    if [[ -z "$JOB_NAME" ]]; then
        echo -e "${RED}❌ Error: Job name is required${NC}"
        exit 1
    fi
    
    # Get notification details
    local notification_details=$(get_notification_details "$NOTIFICATION_TYPE" "$JOB_NAME" "$STATUS")
    local title=$(echo "$notification_details" | cut -d'|' -f1)
    local default_message=$(echo "$notification_details" | cut -d'|' -f2)
    local status=$(echo "$notification_details" | cut -d'|' -f3)
    local color=$(echo "$notification_details" | cut -d'|' -f4)
    
    # Use provided message or default
    local final_message="${MESSAGE:-$default_message}"
    
    # Display notification details
    echo -e "${CYAN}📋 Notification Details:${NC}"
    echo -e "  Type: $NOTIFICATION_TYPE"
    echo -e "  Title: $title"
    echo -e "  Message: $final_message"
    echo -e "  Job: $JOB_NAME"
    echo -e "  Status: $status"
    echo -e "  Color: $color"
    
    # Create and send the message
    local message_json=$(create_teams_message "$title" "$final_message" "$status" "$color" "$JOB_NAME")
    send_teams_notification "$message_json"
    
    echo -e "${GREEN}✅ Notification script completed${NC}"
}

# Run main function
main "$@"

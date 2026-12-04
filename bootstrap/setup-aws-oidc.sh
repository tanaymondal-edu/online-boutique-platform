#!/usr/bin/env bash
# ==============================================================================
# GitHub Actions OIDC Bootstrap Script for AWS
#
# Purpose:
#   Configures keyless authentication (OIDC) in any AWS account so GitHub
#   Actions can assume an IAM Role with short-lived credentials—no static keys.
#
# How to use (run in AWS CloudShell or any authenticated AWS CLI session):
#   curl -fsSL https://raw.githubusercontent.com/tanaymondal-edu/online-boutique-platform/main/bootstrap/setup-aws-oidc.sh | bash
#
# Output:
#   Prints AWS_ROLE_ARN=... — copy this value into your GitHub Environment
#   secret named AWS_ROLE_ARN.
# ==============================================================================

set -euo pipefail

GITHUB_REPO="tanaymondal-edu/online-boutique-platform"
ROLE_NAME="GitHubActionsPlatformRole"
POLICY_ARN="arn:aws:iam::aws:policy/PowerUserAccess"

# 1. Detect the current AWS Account ID dynamically (works on any sandbox/account)
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
OIDC_ARN="arn:aws:iam::${ACCOUNT_ID}:oidc-provider/token.actions.githubusercontent.com"

echo "Setting up GitHub OIDC for repo '${GITHUB_REPO}' in AWS Account '${ACCOUNT_ID}'..."

# 2. Register GitHub as a trusted OIDC identity provider (skip if already exists)
if ! aws iam get-open-id-connect-provider --open-id-connect-provider-arn "$OIDC_ARN" >/dev/null 2>&1; then
  aws iam create-open-id-connect-provider \
    --url https://token.actions.githubusercontent.com \
    --client-id-list sts.amazonaws.com \
    --thumbprint-list 6938fd4d98bab03faadb97b34396831e3780aea1 >/dev/null
  echo "Created GitHub OIDC provider."
else
  echo "GitHub OIDC provider already exists. Skipping."
fi

# 3. Define Trust Policy: ONLY this GitHub repository can assume the role
TRUST_POLICY=$(cat <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "${OIDC_ARN}"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com"
        },
        "StringLike": {
          "token.actions.githubusercontent.com:sub": "repo:${GITHUB_REPO}:*"
        }
      }
    }
  ]
}
EOF
)

# 4. Create the IAM Role (or update its trust policy if re-running)
if ! aws iam get-role --role-name "$ROLE_NAME" >/dev/null 2>&1; then
  aws iam create-role \
    --role-name "$ROLE_NAME" \
    --assume-role-policy-document "$TRUST_POLICY" >/dev/null
  echo "Created IAM role '${ROLE_NAME}'."
else
  aws iam update-assume-role-policy \
    --role-name "$ROLE_NAME" \
    --policy-document "$TRUST_POLICY"
  echo "Updated trust policy on existing IAM role '${ROLE_NAME}'."
fi

# 5. Attach permissions policy (EC2/VPC/SG/etc. without IAM admin)
aws iam attach-role-policy \
  --role-name "$ROLE_NAME" \
  --policy-arn "$POLICY_ARN"

echo ""
echo "Setup complete! Add this as your GitHub Environment secret:"
echo "AWS_ROLE_ARN=arn:aws:iam::${ACCOUNT_ID}:role/${ROLE_NAME}"

#!/usr/bin/env bash
set -euo pipefail

aws --region us-east-1 ssm get-parameter \
  --name "serag-vault_passwd" \
  --with-decryption \
  --query 'Parameter.Value' \
  --output text

#!/bin/bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LAYERS=(
  "95-backup"
  "90-cloudfront"
  #"80-components"
  "70-frontend-alb"
  "65-acm"
  "50-backend-alb"
  "40-databases"
  "30-bastion"
  "20-sg-rules"
  "10-sg"
  "00-vpc"
)

if ! command -v terraform >/dev/null 2>&1; then
  echo "Error: Terraform is not installed or is not on PATH." >&2
  exit 1
fi

read -r -p "Type DELETE to destroy all Roboshop infrastructure: " confirmation

if [[ "$confirmation" != "DELETE" ]]; then
  echo "Destroy cancelled."
  exit 0
fi

for layer in "${LAYERS[@]}"; do
  echo "Destroying $layer..."
  cd "$ROOT_DIR/$layer"
  terraform init -reconfigure -input=false
  terraform plan -destroy -input=false
  terraform destroy -input=false -auto-approve
done

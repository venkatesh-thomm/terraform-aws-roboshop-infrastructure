#!/bin/bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LAYERS=(
  "00-vpc"
  "10-sg"
  "20-sg-rules"
  "30-bastion"
  "40-databases"
  "50-backend-alb"
  "65-acm"
  "70-frontend-alb"
  #"80-components"
  "90-cloudfront"
  "95-backup"
)

cleanup() {
  for layer in "${LAYERS[@]}"; do
    rm -f "$ROOT_DIR/$layer/terraform.tfplan"
  done
}

trap cleanup EXIT

if ! command -v terraform >/dev/null 2>&1; then
  echo "Error: Terraform is not installed or is not on PATH." >&2
  exit 1
fi

for layer in "${LAYERS[@]}"; do
  echo "Deploying $layer..."
  cd "$ROOT_DIR/$layer"
  terraform init -reconfigure -input=false
  terraform validate
  terraform plan -input=false -out=terraform.tfplan
  terraform apply -input=false terraform.tfplan
done

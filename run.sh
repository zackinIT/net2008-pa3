#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
mkdir -p evidence

if [[ "${1:-}" == "destroy" ]]; then
    terraform -chdir=infra destroy -auto-approve
    exit 0
fi


echo "Building Docker image..."
docker build -t net2008-pa3:1.0 ./app



echo "Initializing Terraform..."
terraform -chdir=infra init

echo "Applying Terraform configuration..."
terraform -chdir=infra apply -auto-approve | tee evidence/terraform_apply.txt



echo "Retrieving student ID from Terraform..."
STUDENT_ID=$(terraform -chdir=infra output -raw student_id_last4)

echo "Configuring report server with Ansible..."
ansible-playbook -i ansible/inventory.ini ansible/site.yml \
    -e "student_id_last4=$STUDENT_ID"

echo "Verifying Ansible idempotence..."
ansible-playbook -i ansible/inventory.ini ansible/site.yml \
    -e "student_id_last4=$STUDENT_ID" | tee evidence/ansible_run2.txt



echo "Retrieving report URL..."
REPORT_URL=$(terraform -chdir=infra output -raw report_url)


echo "Checking report..."
python3 tools/check_report.py "$REPORT_URL" | tee evidence/check_report.txt



curl -fsS "$REPORT_URL/summary.json" -o evidence/summary.json



echo "Pipeline successfully complete!"

#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

# Use the Ansible virtual environment if it exists
if [ -d "$HOME/netops-venv/bin" ]; then
  export PATH="$HOME/netops-venv/bin:$PATH"
fi

if [ "${1:-}" = "destroy" ]; then
  terraform -chdir=infra init -input=false
  terraform -chdir=infra destroy -auto-approve -input=false
  exit 0
fi

mkdir -p evidence
chmod 644 data/access.log

# 1. Build the image
docker build -t net2008-pa3:1.0 app/

# 2. Create the infrastructure
terraform -chdir=infra init -input=false
terraform -chdir=infra apply -auto-approve -input=false -no-color | tee evidence/terraform_apply.txt

# The app container must finish with exit code 0 before Ansible reads the summary
[ "$(docker wait pa3-app)" = "0" ]

STUDENT_ID=$(terraform -chdir=infra output -raw student_id_last4)
REPORT_URL=$(terraform -chdir=infra output -raw report_url)

# 3. Configure the report container, twice
ansible-playbook -i ansible/inventory.ini ansible/site.yml -e "student_id_last4=$STUDENT_ID"
ansible-playbook -i ansible/inventory.ini ansible/site.yml -e "student_id_last4=$STUDENT_ID" | tee evidence/ansible_run2.txt
grep -Eq 'changed=0 .*failed=0' evidence/ansible_run2.txt

# 4. Check the published report
python3 tools/check_report.py "$REPORT_URL" | tee evidence/check_report.txt
curl -fsS "$REPORT_URL/summary.json" > evidence/summary.json
echo "Pipeline finished OK"

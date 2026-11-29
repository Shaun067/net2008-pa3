# net2008-pa3: log summary pipeline

Turns an access log into a summary and publishes it on a small web page, with one command.

- Docker image `net2008-pa3:1.0` (app/) runs `logsum.py` and writes summary.json and summary.xml.
- Terraform (infra/) creates network pa3-net, volume pa3-out, container pa3-app and container pa3-report.
- Ansible (ansible/) installs nginx in pa3-report and publishes the summary and a home page.

Install: Docker, Terraform, Ansible with the community.docker collection (Linux, macOS or WSL 2).
Run: put a log in data/access.log, then `./run.sh`. Open http://localhost:8800
Clean up: `./run.sh destroy`
Evidence of a run is saved in evidence/.

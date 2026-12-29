#!/bin/bash
set -euxo pipefail
curl -sfL https://get.k3s.io | sh -

curl -sfLo /tmp/cwagent.deb https://amazoncloudwatch-agent.s3.amazonaws.com/ubuntu/amd64/latest/amazon-cloudwatch-agent.deb
dpkg -i /tmp/cwagent.deb
cat > /opt/aws/amazon-cloudwatch-agent/etc/config.json <<'JSON'
{"logs":{"logs_collected":{"files":{"collect_list":[
  {"file_path":"/var/log/containers/cloud-app*.log","log_group_name":"/cloud-app/containers","log_stream_name":"{instance_id}"}
]}}}}
JSON
/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a fetch-config -m ec2 -s \
  -c file:/opt/aws/amazon-cloudwatch-agent/etc/config.json

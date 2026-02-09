#!/bin/bash
# auto_vpn.sh - Enhanced Pritunl automation with direct DB insertion (free version compatible)
# Usage: sudo ./auto_vpn.sh <S3_BUCKET_NAME or "-" to skip> <VPC_CIDR>
set -euo pipefail

# -------- CONFIG --------
S3_BUCKET="${S3_BUCKET_NAME}"
VPC_CIDR="${VPC_CIDR}"
PRITUNL_SERVER_NAME="${PROJECT_NAME}-SRV"
PRITUNL_PORT=1094
PRITUNL_PROTOCOL="udp"
PRITUNL_DNS="8.8.8.8"
CREDENTIALS_FILE="Pritunl-Credentials.txt"

# Colors
GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; BLUE='\033[0;34m'; NC='\033[0m'

info(){ echo -e "$${GREEN}[INFO]$${NC} $*"; }
warn(){ echo -e "$${YELLOW}[WARN]$${NC} $*"; }
err(){ echo -e "$${RED}[ERROR]$${NC} $*"; }
step(){ echo -e "$${BLUE}[STEP]$${NC} $*"; }

# Validations
if [[ $EUID -ne 0 ]]; then
  err "Run as root (sudo)."
  exit 1
fi

if [[ -z "$VPC_CIDR" || "$VPC_CIDR" == "-" ]]; then
  err "You must provide a VPC CIDR as the second argument (e.g. 10.0.0.0/16)."
  echo "Usage: sudo $0 <S3_BUCKET_NAME or '-' to skip> <VPC_CIDR>"
  exit 1
fi

# -------- helper --------
get_public_ip(){
  ip=$(curl -s --connect-timeout 3 http://169.254.169.254/latest/meta-data/public-ipv4 2>/dev/null || true)
  ip=$${ip:-$(curl -s --connect-timeout 5 ifconfig.me 2>/dev/null || true)}
  ip=$${ip:-$(curl -s --connect-timeout 5 ipinfo.io/ip 2>/dev/null || true)}
  ip=$${ip:-$(curl -s --connect-timeout 5 icanhazip.com 2>/dev/null || true)}
  ip=$${ip:-$(hostname -I | awk '{print $1}')}
  echo "$${ip}"
}

generate_uuid() {
    python3 -c "import uuid; print(str(uuid.uuid4()))"
}

get_timestamp() {
    python3 -c "import time; print(int(time.time()))"
}

# -------- Step 1: Install repos & packages --------
cleanup_previous_installation(){
  step "Stopping pritunl/mongod if running and removing old repos (best-effort)..."
  systemctl stop pritunl 2>/dev/null || true
  systemctl stop mongod 2>/dev/null || true
  rm -f /etc/yum.repos.d/mongodb-org.repo /etc/yum.repos.d/pritunl.repo 2>/dev/null || true
  dnf clean all || true
}

install_pritunl_and_mongo(){
  step "Installing Pritunl and MongoDB repos & packages..."
  # MongoDB repo
  cat > /etc/yum.repos.d/mongodb-org.repo <<'EOF'
[mongodb-org]
name=MongoDB Repository
baseurl=https://repo.mongodb.org/yum/amazon/2023/mongodb-org/8.0/x86_64/
gpgcheck=1
enabled=1
gpgkey=https://www.mongodb.org/static/pgp/server-8.0.asc
EOF

  # Pritunl repo
  cat > /etc/yum.repos.d/pritunl.repo <<'EOF'
[pritunl]
name=Pritunl Repository
baseurl=https://repo.pritunl.com/stable/yum/amazonlinux/2023/
gpgcheck=1
enabled=1
gpgkey=https://raw.githubusercontent.com/pritunl/pgp/master/pritunl_repo_pub.asc
EOF

  # Install required packages
  dnf -y install jq wget python3 || true

  # Try to install pritunl and mongodb
  if ! dnf -y install pritunl mongodb-org pritunl-openvpn --allowerasing; then
      warn "Full package install failed; retrying with pritunl + mongodb-org"
      dnf -y install pritunl mongodb-org --allowerasing || true
  fi

  systemctl enable --now mongod pritunl || true
  sleep 8
  info "Pritunl and MongoDB installation attempted (check logs if errors)."
}

# -------- Step 2: Get initial creds and save --------
get_initial_credentials(){
  step "Configuring MongoDB URI and retrieving initial credentials..."
  pritunl set-mongodb mongodb://localhost:27017/pritunl 2>/dev/null || true

  # setup-key and default-password
  SETUP_KEY=$(pritunl setup-key 2>/dev/null || true)
  ADMIN_CREDS=$(pritunl default-password 2>/dev/null || true)
  ADMIN_USERNAME=$(echo "$ADMIN_CREDS" | grep -oP 'username: "\K[^"]+' || echo "pritunl")
  ADMIN_PASSWORD=$(echo "$ADMIN_CREDS" | grep -oP 'password: "\K[^"]+' || true)

  if [[ -z "$ADMIN_PASSWORD" ]]; then
    err "Failed to obtain admin password from pritunl default-password."
    err "You may need to complete initial setup manually once the UI is reachable."
    exit 1
  fi

  PUBLIC_IP="$(get_public_ip)"

  cat > "$CREDENTIALS_FILE" <<EOF
===========================================
Pritunl VPN Server Credentials
===========================================
Setup Key: $${SETUP_KEY}
Username: $${ADMIN_USERNAME}
Password: $${ADMIN_PASSWORD}
Web UI: https://$${PUBLIC_IP}
MongoDB: mongodb://localhost:27017/pritunl

Server: $${PRITUNL_SERVER_NAME}
Port: $${PRITUNL_PORT}/$${PRITUNL_PROTOCOL}

Created: $(date -u)
===========================================
EOF

  if [[ -n "$S3_BUCKET" && "$S3_BUCKET" != "-" ]]; then
    if command -v aws >/dev/null 2>&1; then
      aws s3 cp "$CREDENTIALS_FILE" "s3://$${S3_BUCKET}/pritunl/$${CREDENTIALS_FILE}" || warn "Failed S3 upload (check AWS creds/permissions)."
    else
      warn "AWS CLI not installed; skipping S3 upload."
    fi
  fi

  info "Credentials saved to $CREDENTIALS_FILE"
}

# -------- Step 3: Direct database setup --------
setup_pritunl_via_database(){
  step "Setting up Pritunl via direct MongoDB insertion (free version compatible)..."

  # Complete initial setup first
  step "Completing initial setup..."
  SK=$(pritunl setup-key 2>/dev/null || true)
  if [[ -n "$SK" ]]; then
    payload=$(jq -n --arg u "$ADMIN_USERNAME" --arg p "$ADMIN_PASSWORD" --arg sk "$SK" --arg mu "mongodb://localhost:27017/pritunl" \
      '{username:$u,password:$p,setup_key:$sk,mongodb_uri:$mu}')
    curl -sk -X POST "https://localhost/setup" -H "Content-Type: application/json" -d "$payload" >/dev/null 2>&1 || true
    sleep 3
  fi

  # Stop pritunl temporarily
  systemctl stop pritunl || true
  sleep 3

  # Generate IDs and network
  SERVER_ID=$(generate_uuid)
  TIMESTAMP=$(get_timestamp)
  # Generate random network in 192.168.x.0/24 range
  RANDOM_OCTET=$((RANDOM % 254 + 1))
  SERVER_NETWORK="192.168.$${RANDOM_OCTET}.0/24"

  info "Server ID: $SERVER_ID"
  info "Using network: $SERVER_NETWORK"



  # Create server
  step "Creating server '$PRITUNL_SERVER_NAME' in database..."
  mongosh --quiet pritunl --eval "
  db.servers.insertOne({
      '_id': ObjectId(),
      'id': '$SERVER_ID',
      'name': '$PRITUNL_SERVER_NAME',
      'status': false,
      'uptime': null,
      'users_online': 0,
      'users_total': 0,
      'org_count': 0,
      'port': $PRITUNL_PORT,
      'protocol': '$PRITUNL_PROTOCOL',
      'dh_params': null,
      'dh_param_bits': 2048,
      'mode': 'tunnel',
      'network': '$SERVER_NETWORK',
      'network_mode': 'tunnel',
      'network_start': null,
      'network_end': null,
      'network6': null,
      'network_start6': null,
      'network_end6': null,
      'restrict_routes': true,
      'bind_address': '0.0.0.0',
      'ipv6': false,
      'ipv6_firewall': true,
      'dns_servers': ['$PRITUNL_DNS'],
      'search_domain': '',
      'otp_auth': false,
      'cipher': 'aes128',
      'hash': 'sha1',
      'ca_certificate': null,
      'certificate': null,
      'private_key': null,
      'tls_auth_key': null,
      'dh_params': null,
      'inter_client': true,
      'ping_interval': 10,
      'ping_timeout': 60,
      'link_ping_interval': 1,
      'link_ping_timeout': 5,
      'allowed_devices': null,
      'max_clients': 2000,
      'replica_count': 1,
      'debug': false,
      'multi_device': false,
      'dns_mapping': false,
      'route_dns': true,
      'client_to_client': false,
      'keepalive_ping': 10,
      'keepalive_timeout': 120,
      'max_devices': 1,
      'pre_connect_msg': '',
      'mss_fix': 0,
      'multihome': false,
      'log': false,
      'wg': false,
      'port_wg': 51820,
      'network_wg': null,
      'network_start_wg': null,
      'network_end_wg': null,
      'restrict_routes_wg': true,
      'ipv6_wg': false,
      'allowed_devices_wg': null,
      'routes': [],
      'organizations': [],
      'created': new Date($TIMESTAMP * 1000)
  });
  " || warn "Server creation may have failed"




  # Replace 0.0.0.0/0 route with VPC CIDR
  step "Replacing default 0.0.0.0/0 route with VPC CIDR route ($VPC_CIDR)..."
  ROUTE_ID=$(generate_uuid)
  mongosh --quiet pritunl --eval "
  // Remove 0.0.0.0/0 route
  db.servers.updateOne(
      {'id': '$SERVER_ID'},
      {\$pull: {'routes': {'network': '0.0.0.0/0'}}}
  );
  // Add VPC CIDR route
  db.servers.updateOne(
      {'id': '$SERVER_ID'},
      {\$push: {
          'routes': {
              'id': '$ROUTE_ID',
              'network': '$VPC_CIDR',
              'comment': 'VPC CIDR route',
              'nat': false,
              'nat_interface': null,
              'nat_netmap': null,
              'advertise': false,
              'vpc_region': null,
              'vpc_id': null,
              'net_gateway': false
          }
      }}
  );
  " || warn "Route configuration may have failed"



  # Restart pritunl
  step "Starting Pritunl service..."
  systemctl start pritunl
  sleep 10

  info "Database setup completed. Server: $SERVER_ID"
}

install_cloudwatch(){
  step "Installing and configuring CloudWatch agent for monitoring..."

  echo "=== Updating system packages ==="
  sudo dnf update -y

  echo "=== Installing Amazon CloudWatch Agent ==="
  sudo dnf install -y amazon-cloudwatch-agent

  echo "=== Creating configuration directory ==="
  sudo mkdir -p /opt/aws/amazon-cloudwatch-agent/bin

  echo "=== Writing CloudWatch Agent config.json ==="
  sudo tee /opt/aws/amazon-cloudwatch-agent/bin/config.json > /dev/null << 'EOF'
{
    "agent": {
        "metrics_collection_interval": 60,
        "run_as_user": "root"
    },
    "metrics": {
        "aggregation_dimensions": [
            ["InstanceId"]
        ],
        "append_dimensions": {
            "AutoScalingGroupName": "$${aws:AutoScalingGroupName}",
            "InstanceId": "$${aws:InstanceId}"
        },
        "metrics_collected": {
            "disk": {
                "measurement": [
                    "used_percent"
                ],
                "metrics_collection_interval": 60,
                "resources": [
                    "/"
                ]
            },
            "mem": {
                "measurement": [
                    "mem_used_percent"
                ],
                "metrics_collection_interval": 60
            }
        }
    }
}
EOF

  echo "=== Starting CloudWatch Agent with config.json ==="
  sudo amazon-cloudwatch-agent-ctl \
      -a fetch-config \
      -m ec2 \
      -c file:/opt/aws/amazon-cloudwatch-agent/bin/config.json \
      -s

  echo "=== Enabling CloudWatch Agent to start on boot ==="
  sudo systemctl enable amazon-cloudwatch-agent

  echo "=== Checking CloudWatch Agent status ==="
  sudo systemctl status amazon-cloudwatch-agent --no-pager

  echo "=== Tail logs to verify startup ==="
  sudo tail -n 20 /opt/aws/amazon-cloudwatch-agent/logs/amazon-cloudwatch-agent.log || true

  echo "=== CloudWatch Agent installation complete! ==="
}

# -------- Summary --------
display_summary(){
  PUBLIC_IP="$(get_public_ip)"
  info "==========================================================================="
  info "Pritunl Installation & configuration complete via direct database setup!"
  echo ""
  info "Web Interface: https://$${PUBLIC_IP}"
  info "Username: $${ADMIN_USERNAME}"
  info "Password: $${ADMIN_PASSWORD}"
  echo ""
  info "Server: $${PRITUNL_SERVER_NAME}"
  info "Port: $${PRITUNL_PORT}/$${PRITUNL_PROTOCOL}"
  info "VPC Route: $${VPC_CIDR} (nat=false)"
  echo ""
  info "Local credential file: $${CREDENTIALS_FILE}"
  if [[ -n "$S3_BUCKET" && "$S3_BUCKET" != "-" ]]; then
    info "Credentials uploaded (attempted) to: s3://$${S3_BUCKET}/client/"
  fi
  echo ""
  info "Note: You may need to start the server manually from the web interface"
  info "after logging in, or wait a few minutes for full initialization."
  info "==========================================================================="
}

# -------- Main flow --------
main(){
  cleanup_previous_installation
  install_pritunl_and_mongo
  get_initial_credentials
  setup_pritunl_via_database
  install_cloudwatch
  display_summary
}

main "$@"

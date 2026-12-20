#!/usr/bin/env bash
set -euo pipefail

# Standalone 1-command installer for ANY Ubuntu/Debian VPS (AWS, DigitalOcean, Hetzner, Vultr, Oracle)
# Usage: sudo bash install.sh [sni_domain] [port]

SNI_DOMAIN="${1:-www.microsoft.com}"
VPN_PORT="${2:-443}"
PROFILE_NAME="${3:-Stealth-VPN}"

if [ "$(id -u)" -ne 0 ]; then
  echo "Please run with sudo: sudo bash install.sh"
  exit 1
fi

echo "[1/4] Opening firewall port $VPN_PORT (if iptables exists)..."
if command -v iptables >/dev/null 2>&1; then
  iptables -I INPUT 1 -p tcp --dport "$VPN_PORT" -j ACCEPT || true
  command -v netfilter-persistent >/dev/null 2>&1 && netfilter-persistent save || true
fi

echo "[2/4] Enabling TCP BBR..."
cat << 'EOF' > /etc/sysctl.d/99-bbr.conf
net.core.default_qdisc = fq
net.ipv4.tcp_congestion_control = bbr
EOF
sysctl --system >/dev/null 2>&1 || true

echo "[3/4] Installing Xray-core..."
apt-get update -y
apt-get install -y curl openssl
bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install

echo "[4/4] Generating keys and starting VLESS + Reality..."
UUID=$(xray uuid)
SHORT_ID=$(openssl rand -hex 8)
KEY_OUTPUT=$(xray x25519)

PRIVATE_KEY=$(echo "$KEY_OUTPUT" | awk -F': ' '/Private[ _]?[Kk]ey/ {print $2; exit}' | tr -d '[:space:]')
PUBLIC_KEY=$(echo "$KEY_OUTPUT" | awk -F': ' '/Public[ _]?[Kk]ey|^Password/ {print $2; exit}' | tr -d '[:space:]')
PUBLIC_IP=$(curl -4 -fsSL --max-time 10 https://api.ipify.org || curl -4 -fsSL --max-time 10 https://ifconfig.me)

cat << EOF > /usr/local/etc/xray/config.json
{
  "log": { "loglevel": "warning" },
  "inbounds": [
    {
      "listen": "0.0.0.0",
      "port": $VPN_PORT,
      "protocol": "vless",
      "settings": {
        "clients": [{ "id": "$UUID", "flow": "xtls-rprx-vision" }],
        "decryption": "none"
      },
      "streamSettings": {
        "network": "tcp",
        "security": "reality",
        "realitySettings": {
          "show": false,
          "dest": "$SNI_DOMAIN:443",
          "xver": 0,
          "serverNames": ["$SNI_DOMAIN"],
          "privateKey": "$PRIVATE_KEY",
          "shortIds": ["$SHORT_ID"]
        }
      },
      "sniffing": {
        "enabled": true,
        "destOverride": ["http", "tls", "quic"]
      }
    }
  ],
  "outbounds": [{ "protocol": "freedom", "tag": "direct" }]
}
EOF

systemctl enable xray
systemctl restart xray

VLESS_LINK="vless://$UUID@$PUBLIC_IP:$VPN_PORT?type=tcp&security=reality&pbk=$PUBLIC_KEY&fp=chrome&sni=$SNI_DOMAIN&sid=$SHORT_ID&spx=%2F&flow=xtls-rprx-vision#$PROFILE_NAME"

echo ""
echo "=========================================="
echo "  Your Stealth VPN is LIVE!"
echo "=========================================="
echo "Server IP : $PUBLIC_IP"
echo "Port      : $VPN_PORT"
echo "SNI       : $SNI_DOMAIN"
echo ""
echo "Paste this link into Hiddify or V2Box:"
echo "$VLESS_LINK"
echo "=========================================="

# 1-Click Stealth VPN (VLESS + Reality)

Spin up your **own** private, DPI-resistant **VLESS + Reality** VPN on **Oracle Cloud Always Free** — **no Terminal, no SSH, no admin panel clicking**.

Your traffic is camouflaged to look like normal TLS 1.3 HTTPS browsing to a site like `www.microsoft.com:443`, so strict campus/hotel Wi-Fi firewalls can't easily spot or block it.

> **Everyone gets their own server.** Nothing is shared, no keys are hardcoded, and nobody else touches your traffic.

---

## Option 1: 1-Click Deploy to Oracle Cloud (Recommended)

After you push this repo to GitHub, **replace `anushkasenmehar1208-hub/stealth-vpn-oracle`** below with your real repo path so the button points straight to your `main` branch zip:

[![Deploy to Oracle Cloud](https://oci-resourcemanager-plugin.plugins.oci.oraclecloud.com/latest/deploy-to-oracle-cloud.svg)](https://cloud.oracle.com/resourcemanager/stacks/create?zipUrl=https://github.com/anushkasenmehar1208-hub/stealth-vpn-oracle/archive/refs/heads/main.zip)

### Steps
1. Have an **Oracle Cloud** account (Always Free tier works).
2. Click **Deploy to Oracle Cloud** above and sign in to your Oracle account.
3. Click **Next** → **Create** (accept the defaults; pick your preferred disguise website if you want).
4. On the stack page, click **Terraform actions → Apply**.
5. Wait ~2 minutes after Apply finishes, then open the **`qr_setup_page_url`** shown under **Outputs** in your browser.
6. Scan the **QR code** (or copy the `vless://` link) in:
   - **Android / iOS / Mac / Windows:** [Hiddify](https://hiddify.com/) *(recommended)*
   - **iOS / Mac:** V2Box *(App Store)*
7. Click **Done — Close This Page Forever** on the setup page. *(It also auto-closes after 30 minutes even if you forget.)*

---

## Option 2: Any Other Ubuntu/Debian VPS (1 Command)

Works on AWS, DigitalOcean, Hetzner, Vultr, or an existing Oracle VM:

```bash
sudo bash <(curl -fsSL https://raw.githubusercontent.com/anushkasenmehar1208-hub/stealth-vpn-oracle/main/scripts/install.sh)
```

*(If your shell drops `/dev/fd/63` with `sudo`, download first:)*

```bash
curl -fsSL https://raw.githubusercontent.com/anushkasenmehar1208-hub/stealth-vpn-oracle/main/scripts/install.sh -o /tmp/install.sh && sudo bash /tmp/install.sh
```

Paste the printed `vless://...` link into **Hiddify** or **V2Box** and connect.

---

## What It Sets Up Automatically
- Network (VCN, Internet Gateway, Route Table, Public Subnet)
- Security List rule for **TCP `443`** (HTTPS camouflage) + temporary port `8080` (auto-removed when setup page closes)
- Ubuntu 22.04 Always Free VM (`VM.Standard.E2.1.Micro`)
- `iptables` firewall rule saved persistently
- **TCP BBR** enabled for faster speeds on high-latency/flaky Wi-Fi
- Fresh **Xray-core** with randomly generated `UUID`, `x25519` keys, and `ShortID`
- Offline server-side QR code page (your keys are **never** sent to any third-party QR site)

## Responsible Use
Only use this on networks where you are authorized to use encrypted tunnels, and always respect your university or ISP's acceptable use policies.

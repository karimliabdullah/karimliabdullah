#!/usr/bin/env bash
# ──────────────────────────────────────────────────────────────────────
# CAI (Cybersecurity AI) one-shot installer for Kali Linux
# Run this INSIDE your Kali VM. It installs the recon tools + CAI.
#
#   1) Save this file in Kali (or paste it into a file called install.sh)
#   2) chmod +x install.sh
#   3) ./install.sh
#   4) edit ~/cai/.env to add your API key, then:  cd ~/cai && ./run.sh
#
# Only use CAI against sites you own or are authorized to test.
# ──────────────────────────────────────────────────────────────────────
set -euo pipefail

echo "==> [1/5] Updating package lists..."
sudo apt-get update -y

echo "==> [2/5] Installing recon tools CAI drives (nmap, nuclei, ffuf, sqlmap, nikto)..."
sudo apt-get install -y python3 python3-venv python3-pip nmap nuclei ffuf sqlmap nikto curl wget git

echo "==> [3/5] Creating CAI workspace at ~/cai ..."
mkdir -p "$HOME/cai"
cd "$HOME/cai"
python3 -m venv .cai-venv

echo "==> [4/5] Installing cai-framework (with the pydantic fix for the archived build)..."
./.cai-venv/bin/pip install --quiet --upgrade pip
./.cai-venv/bin/pip install --quiet cai-framework
# The archived cai-framework 0.5.10 ships mcp 1.5.0, which breaks on new pydantic.
# Pin the known-good version:
./.cai-venv/bin/pip install --quiet 'pydantic==2.10.6'

echo "==> [5/5] Writing config template and run helper..."
cat > .env <<'ENVEOF'
# Pick ONE model + fill in its matching key, then save this file.
CAI_MODEL=anthropic/claude-sonnet-4-5
ANTHROPIC_API_KEY=
# CAI_MODEL=openai/gpt-4o
# OPENAI_API_KEY=

# Safety rails — keep these on:
CAI_PRICE_LIMIT=5
CAI_MAX_TURNS=30
CAI_STREAM=true
CAI_WORKSPACE=cai_workspace
ENVEOF

cat > run.sh <<'RUNEOF'
#!/usr/bin/env bash
cd "$(dirname "$0")"
exec ./.cai-venv/bin/cai
RUNEOF
chmod +x run.sh

echo ""
echo "============================================================"
echo " DONE. CAI is installed at ~/cai"
echo ""
echo " Next:"
echo "   1) Open ~/cai/.env and paste in your API key"
echo "   2) Run:  cd ~/cai && ./run.sh"
echo ""
echo " Verify recon tools:  nmap --version ; nuclei -version"
echo " Use only on sites you own or are authorized to test."
echo "============================================================"

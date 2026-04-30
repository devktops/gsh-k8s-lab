#!/usr/bin/env bash
set -euo pipefail

# ── Colour helpers ────────────────────────────────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'

note() { echo -e "${CYAN}${BOLD}[~]${NC} $*"; }
ok()   { echo -e "${GREEN}${BOLD}[✓]${NC} $*"; }
warn() { echo -e "${YELLOW}${BOLD}[!]${NC} $*"; }
fail() { echo -e "${RED}${BOLD}[✗]${NC} $*" >&2; exit 1; }

# ── Banner ────────────────────────────────────────────────────────────────────
echo -e "\n${BLUE}${BOLD}"
cat <<'BANNER'
    __ __      __                          __          __
   / //_/_  __/ /_  ___  _________  ___  / /   ____ _/ /_
  / ,<  / / / __ \/ _ \/ ___/ __ \/ _ \/ /   / __ `/ __ \
 / /| |/ /_/ /_/ /  __/ /  / / / /  __/ /___/ /_/ / /_/ / by DevKTOps
/_/ |_|\__,_/_.___/\___/_/  /_/ /_/\___/_____/\__,_/_.___/
BANNER
echo -e "${NC}"
echo -e "  ${CYAN}Google Cloud Shell Edition${NC}\n"

# ── Prerequisites ─────────────────────────────────────────────────────────────
note "Checking prerequisites..."

command -v docker &>/dev/null \
  || fail "docker not found — is Docker running in Cloud Shell?"

if docker compose version &>/dev/null 2>&1; then
  COMPOSE="docker compose"
elif command -v docker-compose &>/dev/null 2>&1; then
  COMPOSE="docker-compose"
else
  fail "docker compose / docker-compose not found"
fi

command -v curl &>/dev/null || fail "curl not found"

ok "Docker : $(docker --version | awk '{gsub(/,/,""); print $3}')"
ok "Compose: $($COMPOSE version --short 2>/dev/null || echo 'available')"

# ── Write compose config ──────────────────────────────────────────────────────
WORK_DIR="$HOME/.devktops-k8s-lab"
mkdir -p "$WORK_DIR"

cat > "$WORK_DIR/docker-compose.yml" << 'COMPOSE'
services:

  k3s:
    image: rancher/k3s:v1.31.4-k3s1
    hostname: k3s-node
    command: server --disable=traefik --disable=servicelb --disable=metrics-server --tls-san=k3s
    privileged: true
    volumes:
      - k3s-config:/etc/rancher/k3s
      - k3s-data:/var/lib/rancher/k3s
    restart: unless-stopped
    healthcheck:
      test: ["CMD-SHELL", "kubectl get nodes | grep -q Ready"]
      interval: 10s
      timeout: 5s
      retries: 30
      start_period: 30s

  node:
    image: devktops/k8s-lab-node:latest
    depends_on:
      k3s:
        condition: service_healthy
    volumes:
      - k3s-config:/k3s-config:ro
    restart: unless-stopped

  labapi:
    image: devktops/k8s-lab-api:latest
    depends_on:
      k3s:
        condition: service_healthy
    volumes:
      - k3s-config:/k3s-config:ro
      - lab-state:/data
    restart: unless-stopped

  portal:
    image: devktops/k8s-lab-portal:latest
    ports:
      - "8080:8080"
    depends_on:
      - node
      - labapi
    restart: unless-stopped
    healthcheck:
      test: ["CMD", "curl", "-sf", "http://localhost:8080/healthz"]
      interval: 5s
      timeout: 3s
      retries: 18
      start_period: 10s

volumes:
  k3s-config:
  k3s-data:
  lab-state:
COMPOSE

cd "$WORK_DIR"

# ── Tear down any previous run ────────────────────────────────────────────────
note "Cleaning up any previous lab instance..."
$COMPOSE down --remove-orphans --volumes 2>/dev/null || true
ok "Environment clean"

# ── Pull images ───────────────────────────────────────────────────────────────
note "Pulling lab images..."
$COMPOSE pull
ok "Images ready"

# ── Start the stack ───────────────────────────────────────────────────────────
note "Starting lab stack..."
$COMPOSE up -d
ok "Stack started"

# ── Wait for portal health ────────────────────────────────────────────────────
note "Waiting for Kubernetes cluster and lab portal to be ready..."
warn "k3s takes ~60 seconds to initialise on first start — please be patient."
MAX_WAIT=180
ELAPSED=0
until curl -sf http://localhost:8080/healthz &>/dev/null; do
  if [[ $ELAPSED -ge $MAX_WAIT ]]; then
    warn "Health check timed out. Dumping logs:"
    $COMPOSE logs --tail=20 k3s
    $COMPOSE logs --tail=20 portal
    fail "Lab did not become healthy within ${MAX_WAIT}s"
  fi
  sleep 3; ELAPSED=$((ELAPSED + 3))
  echo -ne "\r  ${CYAN}Waiting...${NC} ${ELAPSED}s / ${MAX_WAIT}s   "
done
echo -e "\r  ${GREEN}${BOLD}[✓]${NC} Lab is ready!                         "

# ── Done ──────────────────────────────────────────────────────────────────────
echo ""
echo -e "${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "  ${GREEN}${BOLD}Lab environment is ready!${NC}"
echo -e "${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"
echo -e "  ${CYAN}1. Open the lab portal${NC}"
echo -e "     Click ${BOLD}Web Preview${NC} (top-right) → ${BOLD}Preview on port 8080${NC}\n"
echo -e "  ${CYAN}2. Enter the access token provided by your instructor${NC}\n"
echo -e "  ${CYAN}3. Stop the lab when finished${NC}"
echo -e "     ${BOLD}cd ~/.devktops-k8s-lab && ${COMPOSE} down --volumes${NC}\n"
echo -e "${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"

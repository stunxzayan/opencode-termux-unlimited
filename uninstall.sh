#!/data/data/com.termux/files/usr/bin/bash
# OpenCode Termux Unlimited Uninstaller
# Clean removal of binaries, daemons, and proxies

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

echo -e "${CYAN}${BOLD}=== OpenCode Termux Unlimited Uninstaller ===${NC}"

echo "[*] Stopping active background daemons..."
# Stop only this install's proxy/bridge via their own managers (PID-scoped),
# never a broad `pkill -9 -f opencode2api` that could hit another harness.
[ -x "$HOME/.local/bin/opencode-proxy" ] && "$HOME/.local/bin/opencode-proxy" stop >/dev/null 2>&1 || true
[ -x "$HOME/.local/bin/openrouter-bridge" ] && "$HOME/.local/bin/openrouter-bridge" stop >/dev/null 2>&1 || true

echo "[*] Removing installed binaries and wrappers..."
# >>> launcher command cleanup (preserve native opencode)
rm -f "$HOME/.local/bin/opencode" 2>/dev/null || true
rm -f "$HOME/.local/bin/opencode-bin" 2>/dev/null || true
rm -f "$HOME/.local/bin/opencode-bin.orig" 2>/dev/null || true
rm -f "$HOME/.local/bin/opencode-proxy" 2>/dev/null || true
rm -f "$HOME/.local/bin/openrouter-bridge" 2>/dev/null || true
rm -f "${PREFIX:-/data/data/com.termux/files/usr}/bin/opencode-unlimited" 2>/dev/null || true
# Remove the legacy `opencode` command only when it is our symlink.
if [ -L "${PREFIX:-/data/data/com.termux/files/usr}/bin/opencode" ] && \
   [ "$(readlink "${PREFIX:-/data/data/com.termux/files/usr}/bin/opencode" 2>/dev/null || true)" = "$HOME/.local/bin/opencode" ]; then
    rm -f "${PREFIX:-/data/data/com.termux/files/usr}/bin/opencode" 2>/dev/null || true
fi
# <<< launcher command cleanup

echo "[*] Removing proxy runtimes and engines..."
rm -rf "$HOME/.opencode-proxy"
rm -rf "$HOME/.local/share/openrouter-bridge"

# ~/.config/opencode is shared with the native OpenCode installation (it holds
# service.json, cli.json, and the real opencode.jsonc). Never delete it here.
# The proxy entry can be removed from opencode.jsonc by hand if desired.
echo "[*] Preserving ~/.config/opencode (shared with native OpenCode; edit it by hand if you want the proxy provider removed)."
rm -rf "$HOME/.config/openrouter-bridge" 2>/dev/null || true

echo -e "\n${GREEN}${BOLD}[✓] Uninstallation complete! OpenCode has been removed cleanly.${NC}"

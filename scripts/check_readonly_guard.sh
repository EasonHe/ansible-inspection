#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="${1:-.}"
FOUND=0

FORBIDDEN_PATTERNS=(
  "systemctl[[:space:]]+restart"
  "systemctl[[:space:]]+reload"
  "systemctl[[:space:]]+stop"
  "systemctl[[:space:]]+start"
  "service[[:space:]].*[[:space:]]restart"
  "service[[:space:]].*[[:space:]]reload"
  "nginx[[:space:]]+-s[[:space:]]+reload"
  "kubectl[[:space:]]+apply"
  "kubectl[[:space:]]+delete"
  "kubectl[[:space:]]+patch"
  "kubectl[[:space:]]+edit"
  "kubectl[[:space:]]+scale"
  "kubectl[[:space:]]+rollout[[:space:]]+restart"
  "kubectl[[:space:]]+replace"
  "kubectl[[:space:]]+create"
  "helm[[:space:]]+install"
  "helm[[:space:]]+upgrade"
  "helm[[:space:]]+uninstall"
  "redis-cli[[:space:]].*config[[:space:]]+set"
  "redis-cli[[:space:]].*flushall"
  "redis-cli[[:space:]].*flushdb"
  "rm[[:space:]]+-rf"
  "sed[[:space:]]+-i"
  "iptables[[:space:]]"
  "firewall-cmd"
  "crontab[[:space:]]"
  "ansible.builtin.lineinfile"
  "ansible.builtin.blockinfile"
  "ansible.builtin.replace"
  "ansible.builtin.yum"
  "ansible.builtin.apt"
  "ansible.builtin.dnf"
  "ansible.builtin.service"
  "ansible.builtin.systemd"
  "ansible.builtin.cron"
  "ansible.builtin.user"
  "ansible.builtin.group"
)

for pattern in "${FORBIDDEN_PATTERNS[@]}"; do
  if grep -RInE "$pattern" "$BASE_DIR/playbooks" "$BASE_DIR/roles" 2>/dev/null; then
    echo "FORBIDDEN PATTERN FOUND: $pattern"
    FOUND=1
  fi
done

if [ "$FOUND" -ne 0 ]; then
  echo "Read-only guard failed. Please remove forbidden write/change operations."
  exit 1
fi

echo "Read-only guard passed."

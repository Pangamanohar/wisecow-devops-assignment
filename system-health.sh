#!/usr/bin/env bash
set -Eeuo pipefail

CPU_THRESHOLD="${CPU_THRESHOLD:-80}"
MEM_THRESHOLD="${MEM_THRESHOLD:-80}"
DISK_THRESHOLD="${DISK_THRESHOLD:-80}"
LOG_FILE="${LOG_FILE:-system-health.log}"

cpu_usage() {
  read -r _ user nice system idle iowait irq softirq steal _ < /proc/stat
  local idle1=$((idle + iowait))
  local total1=$((user + nice + system + idle + iowait + irq + softirq + steal))
  sleep 1
  read -r _ user nice system idle iowait irq softirq steal _ < /proc/stat
  local idle2=$((idle + iowait))
  local total2=$((user + nice + system + idle + iowait + irq + softirq + steal))
  local total_delta=$((total2 - total1))
  (( total_delta > 0 )) || { echo 0; return; }
  echo $(((100 * (total_delta - (idle2 - idle1))) / total_delta))
}

{
  echo "===== System health: $(date -Is) ====="
  cpu="$(cpu_usage)"
  mem="$(free | awk '/Mem:/ {printf "%d", ($3/$2)*100}')"
  disk="$(df -P / | awk 'NR==2 {gsub(/%/,"",$5); print $5}')"
  echo "CPU: ${cpu}%"
  echo "Memory: ${mem}%"
  echo "Root filesystem: ${disk}%"
  echo "Running processes: $(ps -e --no-headers | wc -l)"

  (( cpu <= CPU_THRESHOLD )) || echo "ALERT: CPU above ${CPU_THRESHOLD}%"
  (( mem <= MEM_THRESHOLD )) || echo "ALERT: Memory above ${MEM_THRESHOLD}%"
  (( disk <= DISK_THRESHOLD )) || echo "ALERT: Disk above ${DISK_THRESHOLD}%"
  echo
} | tee -a "$LOG_FILE"

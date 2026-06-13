#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://github.com/Dailin521/codex-provider-sync.git"
DEFAULT_TOOL_DIR="${CODEX_PROVIDER_SYNC_DIR:-${HOME}/.codex/.tmp/codex-provider-sync}"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

usage() {
  cat <<'USAGE'
Usage:
  recover.sh status [--codex-home PATH]
  recover.sh sync [--codex-home PATH] [--keep N] [--provider ID]
  recover.sh upstream <codex-provider command...>

Examples:
  recover.sh status
  recover.sh sync
  recover.sh status --codex-home "$HOME/.codex"
  recover.sh upstream switch custom --codex-home "$HOME/.codex"
  recover.sh upstream restore "$HOME/.codex/backups_state/provider-sync/<timestamp>"
USAGE
}

find_node24() {
  local candidates=()

  if [[ -n "${NODE24:-}" ]]; then
    candidates+=("${NODE24}")
  fi

  candidates+=(
    "/opt/homebrew/opt/node/bin/node"
    "/opt/homebrew/bin/node"
    "/usr/local/bin/node"
    "/Applications/Codex.app/Contents/Resources/cua_node/bin/node"
  )

  if command -v node >/dev/null 2>&1; then
    candidates+=("$(command -v node)")
  fi

  if command -v brew >/dev/null 2>&1; then
    local brew_node
    brew_node="$(brew --prefix node 2>/dev/null || true)"
    if [[ -n "${brew_node}" ]]; then
      candidates+=("${brew_node}/bin/node")
    fi
  fi

  local found
  while IFS= read -r found; do
    candidates+=("${found}")
  done < <(find /opt/homebrew/Cellar /usr/local/Cellar -path '*/bin/node' -type f 2>/dev/null || true)

  local candidate major
  for candidate in "${candidates[@]}"; do
    [[ -x "${candidate}" ]] || continue
    major="$("${candidate}" -p 'process.versions.node.split(".")[0]' 2>/dev/null || true)"
    if [[ "${major}" =~ ^[0-9]+$ ]] && (( major >= 24 )); then
      printf '%s\n' "${candidate}"
      return 0
    fi
  done

  return 1
}

ensure_tool() {
  local tool_dir="${1}"

  if [[ -f "${tool_dir}/src/cli.js" ]]; then
    return 0
  fi

  mkdir -p "$(dirname -- "${tool_dir}")"
  git clone "${REPO_URL}" "${tool_dir}"
}

main() {
  if [[ $# -lt 1 ]]; then
    usage
    exit 2
  fi

  local command="$1"
  shift

  case "${command}" in
    status|sync|upstream)
      ;;
    -h|--help|help)
      usage
      return 0
      ;;
    *)
      echo "Unknown command: ${command}" >&2
      usage >&2
      exit 2
      ;;
  esac

  local node_path
  if ! node_path="$(find_node24)"; then
    cat >&2 <<'ERROR'
Could not find Node.js 24+.
codex-provider-sync requires Node 24+ because it uses node:sqlite.
Install Node 24+ or set NODE24=/path/to/node before retrying.
ERROR
    exit 1
  fi

  local tool_dir="${DEFAULT_TOOL_DIR}"
  if [[ -f "${SCRIPT_DIR}/../../codex-provider-sync/src/cli.js" ]]; then
    tool_dir="$(cd -- "${SCRIPT_DIR}/../../codex-provider-sync" && pwd)"
  elif [[ -f "${PWD}/codex-provider-sync/src/cli.js" ]]; then
    tool_dir="${PWD}/codex-provider-sync"
  fi

  ensure_tool "${tool_dir}"

  if [[ "${command}" == "upstream" ]]; then
    exec "${node_path}" "${tool_dir}/src/cli.js" "$@"
  fi

  exec "${node_path}" "${tool_dir}/src/cli.js" "${command}" "$@"
}

main "$@"

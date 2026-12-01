#!/usr/bin/env bash
set -euo pipefail

# Configuration

readonly REPOSITORY_URL='https://github.com/ralessandri/dotfiles.git'
readonly REPOSITORY_BRANCH='main'
readonly -a BASE_PACKAGES=(
  fzf
  gh
  git
  gum
  just
  NetworkManager-wifi
)

repo_dir=''

# Helpers

_die() {
  printf '→ Error: %s\n' "${1}" >&2
  exit 1
}

_show_help() {
  printf 'Usage: install.sh [--dir PATH] [-h|--help]\n\n'
  printf '→ Prepare your Fedora installation for the optional setup steps.\n'
  printf '→ Start with Fedora Everything with the default Core packages, internet and sudo access.\n\n'
  printf 'Options:\n'
  printf '  --dir PATH   Choose where to keep your dotfiles (default: ~/.dotfiles).\n'
  printf '  -h, --help   Show this help and exit.\n\n'
  printf 'Run directly from your terminal:\n'
  printf '  curl -fsSL https://raw.githubusercontent.com/ralessandri/dotfiles/main/install.sh | bash\n'
}

# Option parsing

_parse_options() {
  while (($# > 0)); do
    case "${1}" in
    --dir)
      [[ $# -ge 2 && -n "${2}" && "${2}" != -* ]] || _die '--dir requires a path.'
      repo_dir="${2}"
      shift 2
      ;;
    -h | --help)
      _show_help
      exit 0
      ;;
    *)
      _die "Unknown option: ${1}"
      ;;
    esac
  done
}

# Prerequisite validation

_check_environment() {
  ((EUID != 0)) || _die 'Sign in as your regular user and run this command without sudo.'
  [[ -n "${HOME:-}" && -d "${HOME}" ]] || _die 'Set HOME to your home directory and try again.'

  if [[ ! -r /etc/os-release ]] ||
    ! grep -Eq '^ID=("fedora"|fedora)$' /etc/os-release; then
    _die 'Run this setup on Fedora Linux.'
  fi

  local prerequisite
  for prerequisite in sudo dnf5 systemctl; do
    command -v "${prerequisite}" >/dev/null 2>&1 ||
      _die "Required command is missing: ${prerequisite}"
  done

  repo_dir="${repo_dir:-${HOME}/.dotfiles}"
  if [[ "${repo_dir}" != /* ]]; then
    repo_dir="${PWD}/${repo_dir}"
  fi

  if [[ -e "${repo_dir}" || -L "${repo_dir}" ]]; then
    [[ -e "${repo_dir}/.git" && -f "${repo_dir}/setup/justfile" ]] ||
      _die "Choose another directory with --dir; this is not a dotfiles checkout: ${repo_dir}"
  fi

  printf '→ Enter your sudo password if prompted to install the required packages.\n'
  sudo -v
}

# Installation workflows

_install_base_packages() {
  printf '\n── %s ──\n\n' 'Base packages'
  printf '→ Installing the tools you need for the optional setup steps...\n'
  sudo dnf5 --refresh --setopt=install_weak_deps=False install -y "${BASE_PACKAGES[@]}"
}

_prepare_repository() {
  printf '\n── %s ──\n\n' 'Your dotfiles'

  if [[ -e "${repo_dir}/.git" ]]; then
    printf '→ Using your dotfiles in %s.\n' "${repo_dir}"
    return 0
  fi

  printf '→ Downloading your dotfiles to %s...\n' "${repo_dir}"
  mkdir -p -- "$(dirname -- "${repo_dir}")"
  git clone --branch "${REPOSITORY_BRANCH}" --single-branch -- \
    "${REPOSITORY_URL}" "${repo_dir}"
}

_enable_network_manager() {
  printf '\n── %s ──\n\n' 'Network management'
  printf '→ Enabling network management now and at startup...\n'
  sudo systemctl enable --now NetworkManager.service
}

_show_next_steps() {
  printf '\n── %s ──\n\n' 'Ready to continue'
  printf '→ List the available setup steps and choose what to install next:\n'
  printf '  just --justfile %q --list --list-submodules\n' "${repo_dir}/setup/justfile"
  printf '\n→ Example: install Niri and Dux Shell:\n'
  printf '  just --justfile %q fedora install niri-dms\n' "${repo_dir}/setup/justfile"
}

# Command dispatch

main() {
  _parse_options "${@}"
  _check_environment
  _install_base_packages
  _prepare_repository
  _enable_network_manager
  _show_next_steps
}

main "${@}"

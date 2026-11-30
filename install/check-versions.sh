#!/usr/bin/env bash
# Preflight: reports the exact upstream versions this run will install, so
# staleness/known-vuln pins get caught before anything is installed (e.g.
# nvm pre-0.40.5 was vulnerable to CVE-2026-10796). Read-only — makes no
# changes. Used as a precursor step by install/linux.sh and install/macos.sh;
# can also be run standalone.
set -euo pipefail

log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }

report_nvm() {
    local latest
    latest="$(curl -fsSL https://api.github.com/repos/nvm-sh/nvm/releases/latest | \
        grep -oP '"tag_name":\s*"\K[^"]+' || echo "unknown")"
    log "nvm: will install latest release ($latest) — resolved dynamically, no stale local pin"
}

report_go() {
    local latest
    latest="$(curl -fsSL 'https://go.dev/dl/?mode=json' | \
        grep -oP '"version":\s*"\Kgo[0-9.]+' | head -n1 || echo "unknown")"
    log "go: will install latest stable ($latest), sha256-verified against go.dev's JSON API"
}

report_rustup() {
    log "rustup/cargo: installed via rustup's own 'stable' channel, always current"
}

report_bob() {
    local latest
    latest="$(curl -fsSL https://api.github.com/repos/MordechaiHadad/bob/releases/latest | \
        grep -oP '"tag_name":\s*"\K[^"]+' || echo "unknown")"
    log "bob (nvim manager): building from crates.io via cargo; upstream GitHub tag is $latest"
}

main() {
    log "Preflight version check (no changes made yet)"
    report_nvm
    report_go
    report_rustup
    report_bob
    echo
    log "bun/pnpm/starship/docker/homebrew install from the vendor's own 'latest'"
    log "endpoint at run time — no local pin to check; trust is in the vendor's"
    log "install script + TLS, not a version number."
}

main "$@"

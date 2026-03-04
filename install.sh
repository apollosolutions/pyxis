#!/bin/sh
set -eu

# constellation installer
# Usage: curl -fsSL https://raw.githubusercontent.com/apollosolutions/pyxis/main/install.sh | sh
# Pin version: VERSION=0.2.0 curl -fsSL ... | sh

REPO="apollosolutions/pyxis"
BINARY="constellation"

detect_os() {
  case "$(uname -s)" in
    Linux*)  echo "linux" ;;
    Darwin*) echo "darwin" ;;
    *) echo "Error: unsupported OS $(uname -s)" >&2; exit 1 ;;
  esac
}

detect_arch() {
  case "$(uname -m)" in
    x86_64|amd64)  echo "x64" ;;
    aarch64|arm64) echo "arm64" ;;
    *) echo "Error: unsupported architecture $(uname -m)" >&2; exit 1 ;;
  esac
}

resolve_version() {
  if [ -n "${VERSION:-}" ]; then
    echo "v${VERSION#v}"
    return
  fi
  curl -fsSL "https://api.github.com/repos/${REPO}/releases/latest" \
    | grep '"tag_name"' \
    | sed 's/.*"tag_name": *"\([^"]*\)".*/\1/'
}

install_dir() {
  if [ -w /usr/local/bin ]; then
    echo "/usr/local/bin"
  else
    mkdir -p "${HOME}/.local/bin"
    echo "${HOME}/.local/bin"
  fi
}

main() {
  OS="$(detect_os)"
  ARCH="$(detect_arch)"
  TAG="$(resolve_version)"
  ASSET="${BINARY}-${OS}-${ARCH}"
  URL="https://github.com/${REPO}/releases/download/${TAG}/${ASSET}"
  DIR="$(install_dir)"
  DEST="${DIR}/${BINARY}"

  echo "Installing ${BINARY} ${TAG} (${OS}/${ARCH})..."
  echo "  ${URL}"

  curl -fsSL -o "${DEST}" "${URL}"
  chmod +x "${DEST}"

  echo "Installed to ${DEST}"

  case ":${PATH}:" in
    *":${DIR}:"*) ;;
    *) echo "Note: ${DIR} is not in your PATH. Add it:"
       echo "  export PATH=\"${DIR}:\$PATH\"" ;;
  esac

  echo "Run '${BINARY} --help' to get started."
}

main

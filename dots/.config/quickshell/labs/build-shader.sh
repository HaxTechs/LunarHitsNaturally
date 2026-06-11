#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SHADER_IN="$SCRIPT_DIR/shaders/liquid.frag"
SHADER_OUT="$SCRIPT_DIR/shaders/liquid.frag.qsb"

find_qsb() {
    local candidate
    for candidate in qsb qsb-qt6 qsb6 \
        /usr/lib/qt6/bin/qsb \
        /usr/lib/qt6/bin/qsb6 \
        /usr/lib/qt6/bin/qsb-qt6; do
        if command -v "$candidate" >/dev/null 2>&1; then
            command -v "$candidate"
            return 0
        fi
        if [[ -x "$candidate" ]]; then
            printf '%s\n' "$candidate"
            return 0
        fi
    done
    return 1
}

QSB_BIN="$(find_qsb || true)"

if [[ -z "$QSB_BIN" ]]; then
    cat >&2 <<'EOF'
qsb was not found.
Install Qt Shader Tools for your distro:
  Arch:   sudo pacman -S qt6-shadertools
  Fedora: sudo dnf install qt6-qtshadertools-devel
  Ubuntu: sudo apt install qt6-shader-baker
EOF
    exit 1
fi

"$QSB_BIN" --glsl "100 es,120,150" --hlsl 50 --msl 12 \
    -o "$SHADER_OUT" "$SHADER_IN"

printf 'Built %s\n' "$SHADER_OUT"

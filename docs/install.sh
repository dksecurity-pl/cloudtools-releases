#!/bin/sh
# Instalacja CloudTools na macOS i Linuksie: uv (jeśli go nie ma) + menedżer z indeksu wydań, potem GUI.
#
#   curl -LsSf https://dksecurity-pl.github.io/cloudtools-releases/install.sh | sh
#
# Zmienne: CLOUDTOOLS_INDEX (lustro indeksu), CLOUDTOOLS_VERSION (konkretna wersja), CLOUDTOOLS_NO_GUI=1 (bez GUI).
set -eu

INDEX="${CLOUDTOOLS_INDEX:-https://dksecurity-pl.github.io/cloudtools-releases/simple/}"
VERSION="${CLOUDTOOLS_VERSION:-}"
PY="3.12"

if ! command -v uv >/dev/null 2>&1; then
  echo "==> instaluję uv / installing uv"
  curl -LsSf https://astral.sh/uv/install.sh | sh
  PATH="$HOME/.local/bin:$PATH"
  export PATH
fi

SPEC="cloudtools"
[ -n "$VERSION" ] && SPEC="cloudtools==$VERSION"
echo "==> instaluję CloudTools / installing CloudTools ($SPEC)"
# Własny indeks ma pierwszeństwo przed PyPI: paczki CloudTools zawsze z niego (ochrona przed podstawieniem nazwy).
uv tool install --force --python "$PY" --index "$INDEX" "$SPEC"
uv tool update-shell >/dev/null 2>&1 || true

BIN="$(command -v cloudtools || echo "$HOME/.local/bin/cloudtools")"
"$BIN" version
if [ "${CLOUDTOOLS_NO_GUI:-}" != "1" ]; then
  echo "==> uruchamiam GUI / starting the GUI (Ctrl+C kończy / stops)"
  "$BIN" gui
fi

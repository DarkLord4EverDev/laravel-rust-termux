#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SITE="$ROOT/site"
mkdir -p "$SITE"
{
  printf '#!/usr/bin/env bash\nset -Eeuo pipefail\n'
  cat "$ROOT/lib/laravel-cli.sh"
  printf '\ntmo_install\n'
} > "$SITE/install"
{
  printf '#!/usr/bin/env bash\nset -Eeuo pipefail\n'
  cat "$ROOT/lib/laravel-cli.sh"
  printf '\ntmo_upgrade\n'
} > "$SITE/upgrade"
cp "$ROOT/compile.sh" "$SITE/compile"
chmod 755 "$SITE/install" "$SITE/upgrade" "$SITE/compile"

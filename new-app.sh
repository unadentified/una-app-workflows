#!/usr/bin/env bash
# Kickstarter: a new UNA Watch app from the skeleton in this repository.
#
#   ./new-app.sh <slug> "<User Name>" <APP_ID> [target-dir]
#
# The skeleton is a detached copy of fahrplan taken while it worked on hardware: same CMake
# block, service loop, GUI entry, screen manager, tests and tools. No fork link, no
# dependency on fahrplan moving; this repository is the base now.
#
# APP_ID: 16 uppercase hex digits. Keep it stable; it is the app's identity on the watch.
set -euo pipefail

if [ $# -lt 3 ]; then
  sed -n '2,10p' "$0"
  exit 2
fi

slug=$1
user_name=$2
app_id=$3
dest=${4:-"$PWD/$slug"}
here=$(cd "$(dirname "$0")" && pwd)

[ -e "$dest" ] && { echo "refusing: $dest already exists" >&2; exit 1; }

app_name=$(printf '%s' "$slug" | tr -cd '[:alnum:]' | head -c 32)

mkdir -p "$dest"
cp -R "$here/skeleton/." "$dest/"
mv "$dest/app/Software/Apps/__APP__-CMake" "$dest/app/Software/Apps/${app_name}-CMake"

grep -rIl '__APP' "$dest" | while read -r f; do
  sed -i \
    -e "s/__APP_NAME__/${app_name}/g" \
    -e "s/__APP_USER_NAME__/${user_name}/g" \
    -e "s/__APP_ID__/${app_id}/g" \
    -e "s/__APP_FILE__/${app_name}/g" \
    "$f"
done

chmod +x "$dest"/tools/*.sh

printf 'Created %s\n\n  app name   %s\n  watch name %s\n  app id     %s\n\n  cd %s && git init && git add -A && git commit -m "scaffold from una-app-workflows"\n  UNA_SDK=$HOME/una-sdk bash tools/build-all.sh\n' \
  "$dest" "$app_name" "$user_name" "$app_id" "$dest"

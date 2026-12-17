#!/usr/bin/env bash
# Start a new UNA Watch app from the working skeleton.
#
#   ./new-app.sh <slug> "<User Name>" <APP_ID> [target-dir]
#
# The skeleton is fahrplan, whole: its CMake block, its service loop, its GUI entry and
# screen manager, because that is the app we know launches on a watch. Starting from a
# hand-written skeleton is how an app ends up rebooting the watch on launch and nobody can
# say which difference did it.
#
# What the new repository keeps: the whole build and GUI skeleton, its tests and tools.
# What it drops: fahrplan's own domain - the programme feed, its screens, its bridge and its
# docs - because those are fahrplan's subject, not the skeleton's.
#
# APP_ID: 16 uppercase hex digits. Keep it stable; it is the app's identity on the watch.
set -euo pipefail

if [ $# -lt 3 ]; then
  sed -n '2,14p' "$0"
  exit 2
fi

slug=$1
user_name=$2
app_id=$3
dest=${4:-"$PWD/$slug"}

# The skeleton is a commit, not a moving branch: two apps started a month apart should be
# started from the same shape.
FAHRPLAN_REPO=${FAHRPLAN_REPO:-https://github.com/unadentified/una-fahrplan.git}
FAHRPLAN_REF=${FAHRPLAN_REF:-main}

if [ -e "$dest" ]; then
  echo "refusing: $dest already exists" >&2
  exit 1
fi

app_name=$(printf '%s' "$slug" | tr -cd '[:alnum:]' | head -c 32)

git clone -q --depth 1 --branch "$FAHRPLAN_REF" "$FAHRPLAN_REPO" "$dest"
rm -rf "$dest/.git"
# fahrplan's subject, not the skeleton's.
rm -rf "$dest/bridge" "$dest/scripts" "$dest/docs" "$dest/render" "$dest/dist" \
       "$dest/build" "$dest/build-arm" "$dest/Output" "$dest/tools/__pycache__"
rm -f  "$dest"/DATA-SOURCE.md "$dest"/DEVICE.md "$dest"/*.log

old_dir=$(ls -d "$dest"/app/Software/Apps/*-CMake | head -n 1)
new_dir="$dest/app/Software/Apps/${app_name}-CMake"
mv "$old_dir" "$new_dir"

sed -i \
  -e "s/set(APP_NAME \"[^\"]*\")/set(APP_NAME \"${app_name}\")/" \
  -e "s/set(APP_USER_NAME \"[^\"]*\")/set(APP_USER_NAME \"${user_name}\")/" \
  -e "s/set(APP_ID \"[^\"]*\")/set(APP_ID \"${app_id}\")/" \
  -e "s/set(APP_FILE_NAME \"[^\"]*\")/set(APP_FILE_NAME \"${app_name}\")/" \
  "$new_dir/CMakeLists.txt"

if [ -f "$dest/app/app-manifest.json" ]; then
  python3 - "$dest/app/app-manifest.json" "$app_name" "$user_name" "$app_id" <<'PY'
import json, sys
p, name, user, app_id = sys.argv[1:5]
d = json.load(open(p))
d['name'] = user
d['id'] = app_id
d['binary'] = name + 'LVGL_0.0.0-dev.uapp'
d['appVersion'] = '0.0.0'
json.dump(d, open(p, 'w'), indent=2)
open(p, 'a').write('\n')
PY
fi

chmod +x "$dest"/tools/*.sh 2>/dev/null || true

cat <<EOF
Created $dest from fahrplan@$FAHRPLAN_REF

  app name   $app_name
  watch name $user_name
  app id     $app_id

The skeleton builds and runs as it stands. Your first job is to make it yours:

  1. cd $dest && git init && git add -A && git commit -m "scaffold from fahrplan"
  2. UNA_SDK=\$HOME/una-sdk bash tools/build-all.sh     # arm build, .uapp in Output/
  3. Replace the screens in app/Software/Apps/LVGL-GUI/gui/src/screens/ one at a time,
     building after each. Delete fahrplan's screens as you go, not before.
  4. Keep the include order in CMakeLists.txt and the GUI entry: that order is what builds.
EOF

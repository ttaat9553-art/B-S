# BariStore for rootshell. Run from a rootshell tab with:
# sh -c "$(curl -fsSL https://ttaat9553-art.github.io/B-S/install.sh)"
# Downloads the latest successful pairing-import CI build from this fork.
if [ -d /var/minis ]; then
  echo "Open Minis uses its separate installer; this build is for rootshell."
  exit 1
fi
cd ~ || exit 1
if [ -f .baristore/live ] && [ -f bin/baristore.wasm ]; then
  if bin/baristore.wasm --join install; then exit 0; fi
fi
[ -d bin ] || mkdir bin
[ -d .baristore ] || mkdir .baristore
echo "Finding the latest successful BariStore build..."
api="https://api.github.com/repos/ttaat9553-art/B-S"
workflow_id="434874325"
curl -fsSL "$api/actions/workflows/$workflow_id/runs?branch=feature%2Fimport-pairing-file&status=completed&per_page=1" -o .baristore/runs.json || exit 1
if ! grep -Eq '"conclusion"[[:space:]]*:[[:space:]]*"success"' .baristore/runs.json; then
  echo "The latest pairing-import build did not succeed. Try again later."
  rm -f .baristore/runs.json
  exit 1
fi
run_line=$(grep -Eo -m 1 '"id"[[:space:]]*:[[:space:]]*[0-9]+' .baristore/runs.json)
run_id=${run_line#*:}
case "$run_id" in " "*) run_id=${run_id# };; esac
rm -f .baristore/runs.json
if [ -z "$run_id" ]; then
  echo "Could not find a successful build."
  exit 1
fi
curl -fsSL "$api/actions/runs/$run_id/artifacts" -o .baristore/artifacts.json || exit 1
if ! grep -Eq '"name"[[:space:]]*:[[:space:]]*"baristore-wasm"' .baristore/artifacts.json || ! grep -Eq '"expired"[[:space:]]*:[[:space:]]*false' .baristore/artifacts.json; then
  echo "The build artifact is missing or expired. Try again after CI completes."
  rm -f .baristore/artifacts.json
  exit 1
fi
artifact_line=$(grep -Eo -m 1 '"id"[[:space:]]*:[[:space:]]*[0-9]+' .baristore/artifacts.json)
artifact_id=${artifact_line#*:}
case "$artifact_id" in " "*) artifact_id=${artifact_id# };; esac
rm -f .baristore/artifacts.json
if [ -z "$artifact_id" ]; then
  echo "Could not find the BariStore build artifact."
  exit 1
fi
echo "Downloading and installing BariStore..."
curl -fsSL "$api/actions/artifacts/$artifact_id/zip" -o .baristore/baristore.zip || exit 1
if ! unzip -p .baristore/baristore.zip baristore.wasm > bin/baristore.new; then
  rm -f .baristore/baristore.zip bin/baristore.new
  echo "Could not extract baristore.wasm. Make sure unzip is available in rootshell."
  exit 1
fi
rm -f .baristore/baristore.zip
if [ ! -s bin/baristore.new ]; then
  rm -f bin/baristore.new
  echo "The downloaded WASM file is empty."
  exit 1
fi
mv -f bin/baristore.new bin/baristore.wasm || exit 1
bin/baristore.wasm install || exit 1
. ./.rootshellrc
baristore

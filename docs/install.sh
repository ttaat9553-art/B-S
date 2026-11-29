# BariStore for rootshell. Run from a rootshell tab with:
# sh -c "$(curl -fsSL https://raw.githubusercontent.com/ttaat9553-art/B-S/feature/import-pairing-file/docs/install.sh)"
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
curl -fsSL "$api/actions/runs?branch=feature%2Fimport-pairing-file&status=completed&per_page=1" -o .baristore/runs.json || exit 1
if ! grep -q '"conclusion":"success"' .baristore/runs.json; then
  echo "The latest pairing-import build did not succeed. Try again later."
  rm -f .baristore/runs.json
  exit 1
fi
run_id=$(grep -o -m 1 '"id":[0-9]*' .baristore/runs.json | head -n 1 | cut -d: -f2)
rm -f .baristore/runs.json
if [ -z "$run_id" ]; then
  echo "Could not find a successful build."
  exit 1
fi
curl -fsSL "$api/actions/runs/$run_id/artifacts" -o .baristore/artifacts.json || exit 1
if ! grep -q '"name":"baristore-wasm"' .baristore/artifacts.json || grep -q '"expired":true' .baristore/artifacts.json; then
  echo "The build artifact is missing or expired. Try again after CI completes."
  rm -f .baristore/artifacts.json
  exit 1
fi
artifact_id=$(grep -o -m 1 '"id":[0-9]*' .baristore/artifacts.json | head -n 1 | cut -d: -f2)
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

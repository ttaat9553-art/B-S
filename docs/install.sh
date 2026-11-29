# BariStore for rootshell. Run from a rootshell tab with:
# sh -c "$(curl -fsSL https://ttaat9553-art.github.io/B-S/install.sh)"
# Downloads the latest pairing-import build from this fork's GitHub Release.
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
echo "Downloading the latest BariStore pairing-import release..."
release_url="https://github.com/ttaat9553-art/B-S/releases/download/pairing-import/baristore.wasm"
if ! curl -fsSL "$release_url" -o bin/baristore.new; then
  rm -f bin/baristore.new
  echo "Could not download the pairing-import release. Try again after CI completes."
  exit 1
fi
if [ ! -s bin/baristore.new ]; then
  rm -f bin/baristore.new
  echo "The downloaded WASM file is empty."
  exit 1
fi
mv -f bin/baristore.new bin/baristore.wasm || exit 1
echo "Installing BariStore..."
bin/baristore.wasm install || exit 1
. ./.rootshellrc
baristore

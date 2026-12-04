#!/bin/bash

set -eo pipefail
cd "${BASH_SOURCE%/*}/../.." || exit 1

if [ -d local/build ]; then
  echo "Removing existing local/build directory"
  rm -rf local/build
fi

set -x
mkdir -p local/build
pushd local/build

git config --global core.autocrlf false
git config --global core.filemode false

git clone --depth 1 https://chromium.googlesource.com/chromium/tools/depot_tools.git
PATH=$PWD/depot_tools:$PATH
"$PWD/depot_tools/fetch" --no-history devtools-frontend
cd devtools-frontend
npm run build

popd

if [ ! -f local/build/devtools-frontend/out/Default/gen/front_end/entrypoints/js_app/js_app.js ]; then
  echo "Missing build output - something significant changed?"
  exit 1
fi

rm -rf web/front_end
mkdir -p web
cp -r local/build/devtools-frontend/out/Default/gen/front_end web/front_end

set +x # Too much noise from the rename instructions below

# Rename all mixed case paths to lowercase
find web/front_end -depth -print | while read path; do
  lower=$(dirname "$path")/$(basename "$path" | tr 'A-Z' 'a-z')
  if [[ "$path" != "$lower" ]]; then
    mv "$path" "$lower"
  fi
done

#!/bin/sh
# Called from bundle.sh in app/. No external Swift package dependencies.
set -eu
case "$1" in
  debug) optimization=-Onone ;;
  release) optimization=-O ;;
  *) echo "Unknown build configuration: $1" >&2; exit 2 ;;
esac
bin="$2"
mkdir -p "$bin"
compile() {
  echo "    swiftc $1"
  module="$1"
  shift
  swiftc -swift-version 5 -target "$(uname -m)-apple-macosx13.0" \
    -module-cache-path .build/ventura/cache -whole-module-optimization "$optimization" \
    -I "$bin" -I Sources/CLibProc -L "$bin" -module-name "$module" "$@"
}
library() {
  name="$1"
  shift
  compile "$name" -emit-library -static -emit-module -emit-module-path "$bin/$name.swiftmodule" \
    -o "$bin/lib$name.a" "Sources/$name/"*.swift "$@"
}
library FreefallCore
library FreefallClient Sources/FreefallClient/UI/*.swift
compile FreefallApp -o "$bin/FreefallApp" -lFreefallClient -lFreefallCore Sources/FreefallApp/*.swift
compile FixtureApp -o "$bin/FixtureApp" Sources/FixtureApp/*.swift
compile freefall_client -o "$bin/freefall-client" -lFreefallClient -lFreefallCore Sources/freefall-client/*.swift

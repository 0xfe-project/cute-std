#!/bin/sh
set -eu
mkdir -p .cute/only
curl -fsSL "https://github.com/0xfe-project/cute/releases/download/v$1/cute-$1-linux-x64.tar.gz" |
  tar -xz -C .cute/only --strip-components 1
rm -rf .cute/only/lib/Cute

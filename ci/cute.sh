#!/bin/sh
set -eu
[ -d .cute/builtin ] || git clone --depth 1 https://github.com/0xfe-project/cute .cute
(cd .cute && heff build)
mkdir -p .cute/only/bin
cp .cute/.heff/bin/cute .cute/only/bin/
cp -R .cute/builtin .cute/only/

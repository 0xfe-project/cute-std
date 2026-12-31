#!/bin/sh
set -eu
[ -d .cute/lib ] || git clone --depth 1 https://github.com/0xfe-project/cute .cute
(cd .cute && heff build)
mkdir -p .cute/only/bin .cute/only/lib
cp .cute/.heff/bin/cute .cute/only/bin/
cp -R .cute/lib/Builtin .cute/only/lib/

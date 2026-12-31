#!/bin/sh
set -eu
if [ "$(git branch --show-current)" = main ]; then
  site=dev
  ci/cute.sh
else
  site=$(sed -n 's/^cute //p' cute.mod)
  ci/released.sh "$site"
fi
.cute/only/bin/cute doc --link "Builtin=https://0xfe-project.github.io/cute/docs/$site/api" docs/api $(find lib -name '*.ct') docs/reference/*.md

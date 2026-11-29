#!/usr/bin/env bash

# — флаг -e останавливает сборку при ошибке команды,
# — флаг -u помогает заметить обращение к переменной, которой ещё не задали значение.
set -eu

# shellcheck source=common.sh source-path=SCRIPTDIR/lib
source "$(dirname "$0")/lib/common.sh"

require_tools curl

mkdir -p scripts

run_step "Генерируем rewrite.youtube.response.preview.js" scripts/rewrite.youtube.response.preview

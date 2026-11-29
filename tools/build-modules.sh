#!/usr/bin/env bash

# — флаг -e останавливает сборку при ошибке команды,
# — флаг -u помогает заметить обращение к переменной, которой ещё не задали значение.
set -eu

# shellcheck source=common.sh source-path=SCRIPTDIR/lib
source "$(dirname "$0")/lib/common.sh"

require_tools curl jq
require_gnu_sed

mkdir -p modules

# Бывшие шаги «Получаем даты последних изменений» и «Генерируем YT-Premium-V1-RU.module» объединены:
# даты передаются через переменные скрипта, а не через $GITHUB_ENV.
run_step "Генерируем YT-Premium-V1-RU.module" modules/YT-Premium-V1-RU
run_step "Генерируем Certificate.module" modules/Certificate

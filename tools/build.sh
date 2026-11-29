#!/usr/bin/env bash

# Полная локальная сборка: те же раннеры и в том же порядке, что в composite action
# .github/actions/build-shadowrocket-files. Перезаписывает файлы в rules/, scripts/, modules/ и conf/.

# — флаг -e останавливает сборку при ошибке любого раннера,
# — флаг -u помогает заметить обращение к переменной, которой ещё не задали значение.
set -eu

tools_dir=$(dirname "$0")

# BUILD_TIMING, если задана, передаётся в build-conf.sh через окружение.
"$tools_dir/build-rules.sh"
"$tools_dir/build-scripts.sh"
"$tools_dir/build-modules.sh"
"$tools_dir/build-conf.sh"

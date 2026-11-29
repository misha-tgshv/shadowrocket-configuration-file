# Справочник по сборке

Команды сборки и порядок работы описаны в [CONTRIBUTING.md](../CONTRIBUTING.md). Здесь собраны требования и особенности сборки.

## Необходимые утилиты

| Команда                                                          | Утилиты                                                                                      | Установка на macOS                       |
|------------------------------------------------------------------|----------------------------------------------------------------------------------------------|------------------------------------------|
| `./tools/build-conf.sh`                                          | `curl`, `awk`, GNU `sed`                                                                     | `brew install gnu-sed`                   |
| `./tools/build-rules.sh`, `build-scripts.sh`, `build-modules.sh` | `curl`, `dig`, `jq`, `python3`, GNU `sed`, `grep` с ключом `-P`, `awk` с функцией `strftime` | `brew install gnu-sed grep gawk jq`      |
| `./tools/build-on-github.sh`                                     | `git`, `gh`, `rsync`, `realpath`                                                             | `brew install gh`, затем `gh auth login` |
| `actionlint`                                                     | `actionlint`                                                                                 | `brew install actionlint`                |

Генераторы рассчитаны на GNU-утилиты из `ubuntu-latest`. На macOS раннеры сами ставят каталоги `gnubin` установленных GNU-утилит первыми в `PATH`.

## Как устроена сборка

Composite action `.github/actions/build-shadowrocket-files` вызывает раннеры по отдельным шагам в порядке `build-rules.sh`, `build-scripts.sh`, `build-modules.sh`, `build-conf.sh`. `./tools/build.sh` запускает их в том же порядке и останавливается на первой ошибке. По умолчанию время сборки профилей не замеряется. Чтобы включить замер, запустите сборку как `BUILD_TIMING=true ./tools/build.sh` или `BUILD_TIMING=true ./tools/build-conf.sh`.

Каждый раннер запускает генераторы из своего каталога в `tools/` последовательно, отдельным процессом `bash -e`, и перезаписывает одноимённые файлы в соответствующем каталоге артефактов. Генераторы `tools/conf/sr_*.sh` используют шаблон `source/General.txt` из рабочей копии.

Тексты генераторов `tools/rules/`, `tools/scripts/` и `tools/modules/` перенесены дословно из шагов `.github/workflows/run.yml` исходного репозитория. Единственное отличие: в `tools/modules/YT-Premium-V1-RU.sh` даты последних изменений передаются через переменные скрипта, а не через `$GITHUB_ENV`. Подробности см. в [YT-Premium-V1-RU.md](../tools/modules/YT-Premium-V1-RU.md).

## Сборка через GitHub Actions

Для запуска `build-artifacts.yml` используйте версию GitHub CLI, в которой `gh workflow run` возвращает URL запуска. [Справка GitHub CLI](https://cli.github.com/manual/gh_workflow_run).

Перед запуском `./tools/build-on-github.sh`:

- Завершите текущие операции Git, например слияние или `rebase`.
- Убедитесь, что в индексе и рабочей копии нет изменений и неотслеживаемых файлов. Файлы, которые Git игнорирует, допустимы.
- Убедитесь, что SHA локального `HEAD` совпадает с SHA текущей ветки на сервере `origin`.

После сборки скрипт проверяет её SHA и копирует файлы из артефакта `shadowrocket-files` в `conf/`, `modules/`, `rules/` и `scripts/`. Если файлы изменились, скрипт добавляет в индекс Git только артефакты. Коммит не создаётся: проверьте изменения и закоммитьте их вручную.

Скрипт копирует файлы без удаления. Если сборка удалит файл, `build-and-publish.yml` закоммитит удаление, а `build-on-github.sh` оставит локальную копию на месте.

## Абсолютные ссылки

Исходный репозиторий — `misha-tgshv/shadowrocket-configuration-file`.

- Генераторы `sr_ru_mini.conf`, `domains_community.list` и `domain_ips.list` при любой сборке скачивают `source/community.list` и `source/domains.list` из ветки `main` исходного репозитория, а не берут их из рабочей копии.
- В профилях `conf/` адрес `update-url` и правила `RULE-SET` со списками из `rules/` указывают на ветку `main` исходного репозитория. Локальные правки `rules/` профили не используют, пока они не попадут в эту ветку.

## Известные проблемы

См. [build-issues.md](build-issues.md).

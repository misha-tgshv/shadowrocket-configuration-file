# Участие в разработке

Перед подготовкой pull request ознакомьтесь с этим документом: в нём описано, где вносить изменения и как собрать Shadowrocket-файлы локально.

Запускайте команды из корня репозитория.

## Где вносить изменения

> source/ + tools/ + docs/ + .github/

<details>
<summary>Подробнее</summary>

- `source/general-template.conf` — общий шаблон для файлов `conf/`.
- `tools/` — логика сборки.
  - `tools/conf/` — генераторы для файлов `conf/`.
  - `tools/rules/`, `tools/scripts/`, `tools/modules/` — генераторы файлов для `rules/`, `scripts/` и `modules/`.
- `source/community.list` и `source/domains.list` — входные списки доменов.
  - ⚠️ Сборка скачивает их из ветки `main` исходного репозитория, поэтому локальные правки этих файлов в результат сборки не попадают.
- `.github/` — workflows и composite action, которые вызывают раннеры из `tools/`.

</details>

> Файлы в каталогах `conf/`, `rules/`, `modules/` и `scripts/` генерируются сборкой.<br>
> Не пытайтесь редактировать их вручную, изменения будут затерты ежедневным GitHub Actions `build-and-publish.yml`.

Исключение: `rules/domains_discord.list`, `rules/domains_youtube.list` и `rules/voice_ports.list` — списки, которые редактируются вручную.<br>
Сборка их не меняет.

## Сборка

### Частичная локальная сборка

| Команда                    | Обновляет  |
|----------------------------|------------|
| `./tools/build-rules.sh`   | `rules/`   |
| `./tools/build-scripts.sh` | `scripts/` |
| `./tools/build-modules.sh` | `modules/` |
| `./tools/build-conf.sh`    | `conf/`    |

Для быстрой проверки изменений в профилях достаточно `./tools/build-conf.sh`.
Необходимые утилиты перечислены в [docs/build.md](docs/build.md).

### Полная локальная сборка

```bash
./tools/build.sh
```

Запускает четыре раннера в том же порядке, что и CI, и обновляет `conf/`, `rules/`, `modules/` и `scripts/`.

### Полная сборка в GitHub Actions

Позволяет проверить изменения на Linux-раннере GitHub Actions. Нужны `git`, `gh` с выполненным `gh auth login`, `rsync` и `realpath`.

```bash
./tools/build-on-github.sh
```

Запускает workflow `build-artifacts.yml` для текущей ветки и копирует результат в `conf/`, `rules/`, `modules/` и `scripts/`.<br>
Если файлы изменились, добавляет в индекс Git только артефакты. Коммит и push не выполняются.

Перед запуском рабочая копия должна быть чистой, а локальная ветка — совпадать с веткой на `origin`.

## Проверки

- После изменения скриптов в `tools/` проверьте их командами `bash -n` и `shellcheck`.
  Ключи запуска ShellCheck и известные предупреждения описаны в [docs/build-issues.md](docs/build-issues.md#проверка-скриптов-в-shellcheck).
- После изменения `.github/workflows/*.yml` запустите `actionlint`.
  Composite action `.github/actions/build-shadowrocket-files/action.yml` `actionlint` не проверяет, его проверяйте вручную.

## Pull request

- Не включайте в pull request сгенерированные файлы из `conf/`, `rules/`, `modules/` и `scripts/`.
  После слияния в `main` CI пересобирает и коммитит их сам.
- Оформляйте сообщения коммитов по [Conventional Commits](https://www.conventionalcommits.org/ru/v1.0.0/).

## Дополнительная информация

Подробная инструкция — [docs/build.md](docs/build.md): условия запуска, необходимые утилиты, особенности сборки.

Если при сборке возникла ошибка, сверьтесь со списком известных проблем в [docs/build-issues.md](docs/build-issues.md).

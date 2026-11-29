# Отличия `YT-Premium-V1-RU.sh` от исходного workflow

Скрипт `YT-Premium-V1-RU.sh` перенесён из `.github/workflows/run.yml` исходного репозитория с вынужденными отличиями.

## Исходные шаги

В `run.yml` было два шага. Первый шаг получал даты и передавал их второму через `$GITHUB_ENV`:

```bash
# Шаг «Получаем даты последних изменений»
YT_MODULE_DATE=$(curl -s "https://api.github.com/repos/YanbingJiang/Shadowrocket_diy_rules/commits?path=Modules/YT-Premium-V1.module&page=1&per_page=1" | jq -r '.[0].commit.committer.date' | cut -d'T' -f1)
YT_SCRIPT_DATE=$(curl -s "https://api.github.com/repos/Maasea/sgmodule/commits?path=Script/Youtube/youtube.response.js&page=1&per_page=1" | jq -r '.[0].commit.committer.date' | cut -d'T' -f1)
echo "YT_MODULE_DATE=$YT_MODULE_DATE" >> $GITHUB_ENV
echo "YT_SCRIPT_DATE=$YT_SCRIPT_DATE" >> $GITHUB_ENV

# Шаг «Генерируем YT-Premium-V1-RU.module»
curl -sSL https://raw.githubusercontent.com/YanbingJiang/Shadowrocket_diy_rules/refs/heads/main/Modules/YT-Premium-V1.module \
  | sed -E 's/captionLang:zh-Hans/captionLang:off/g; s/lyricLang:zh-Hans/lyricLang:off/g' \
  | sed "1i# Last modified youtube.response.js: ${{ env.YT_SCRIPT_DATE }}" \
  | sed "1i# Last modified YT-Premium-V1: ${{ env.YT_MODULE_DATE }}" > modules/YT-Premium-V1-RU.module
```

## Отличия

1. Оба шага объединены в один скрипт. Даты передаются через переменные этого скрипта.
2. Строки `echo … >> $GITHUB_ENV` удалены. Вне GitHub Actions переменная `$GITHUB_ENV` не задана, и перенаправление `>> $GITHUB_ENV` завершается ошибкой `ambiguous redirect`. Эти переменные использовал только следующий шаг.
3. Выражения GitHub Actions заменены переменными оболочки. Bash не обрабатывает синтаксис `${{ … }}`.
   - `${{ env.YT_SCRIPT_DATE }}` заменено на `${YT_SCRIPT_DATE}`.
   - `${{ env.YT_MODULE_DATE }}` заменено на `${YT_MODULE_DATE}`.

Остальные строки перенесены дословно.

## Влияние на результат

Содержимое `modules/YT-Premium-V1-RU.module` не меняется. GitHub Actions подставлял те же значения до запуска шага, а теперь их подставляет Bash при выполнении.

Есть одно побочное отличие. Раньше `YT_MODULE_DATE` и `YT_SCRIPT_DATE` оставались в окружении задания до его завершения, а теперь их видит только этот скрипт. Остальные шаги и скрипты эти переменные не используют.

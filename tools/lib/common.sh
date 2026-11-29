# Общий код раннеров tools/build-{rules,scripts,modules}.sh. Подключается через source.

# Относительные пути в генераторах считаются от корня проекта.
cd "$(dirname "${BASH_SOURCE[0]}")/../.." || exit 1

# macOS workaround @begin
# Генераторы перенесены из CI (ubuntu-latest) и рассчитаны на GNU-утилиты.
# Если доступен Homebrew, ставим каталоги GNU sed, grep и awk первыми в PATH.
if [[ $(uname -s) == Darwin ]] && command -v brew >/dev/null; then
  brew_prefix=$(brew --prefix)
  PATH="$brew_prefix/opt/gnu-sed/libexec/gnubin:$brew_prefix/opt/grep/libexec/gnubin:$brew_prefix/opt/gawk/libexec/gnubin:$PATH"
  export PATH
fi
# macOS workaround @end

die() {
  printf '%s\n' "$*" >&2
  exit 1
}

require_tools() {
  local tool
  for tool in "$@"; do
    command -v "$tool" >/dev/null || die "Отсутствует $tool"
  done
}

# Однострочная форма `sed "1i…"` есть только в GNU sed.
require_gnu_sed() {
  sed --version >/dev/null 2>&1 ||
    die "Нужен GNU sed. На macOS установите его командой 'brew install gnu-sed'"
}

# Ключ -P (Perl-совместимые выражения) есть только в GNU grep.
require_gnu_grep() {
  echo | grep -P '' >/dev/null 2>&1 ||
    die "Нужен grep с поддержкой -P. На macOS установите GNU grep командой 'brew install grep'"
}

# Функцию strftime не поддерживает awk из macOS.
require_awk_strftime() {
  awk 'BEGIN { strftime("%Y", 0, 1) }' >/dev/null 2>&1 ||
    die "Нужен awk с функцией strftime. На macOS установите gawk командой 'brew install gawk'"
}

# Каждый генератор запускается отдельным процессом bash -e, как отдельный шаг composite action.
run_step() {
  echo "$1"
  bash -e "tools/$2.sh"
}

#!/usr/bin/env bash

# — флаг -e останавливает сборку при ошибке команды,
# — флаг -u помогает заметить обращение к переменной, которой ещё не задали значение.
set -eu

# shellcheck source=common.sh source-path=SCRIPTDIR/lib
source "$(dirname "$0")/lib/common.sh"

require_tools curl dig python3
require_gnu_sed
require_gnu_grep
require_awk_strftime

mkdir -p rules

run_step "Генерируем domains_geo_detect.list" rules/domains_geo_detect
run_step "Получаем только IP-адреса из доменов" rules/domain_ips
run_step "Генерируем domains_community.list" rules/domains_community
run_step "Генерируем domains_antifilter.list" rules/domains_antifilter
run_step "Генерируем ips_antifilter.list" rules/ips_antifilter
run_step "Генерируем domains_refilter.list" rules/domains_refilter
run_step "Генерируем ips_refilter.list" rules/ips_refilter
run_step "Генерируем domains_banking.list" rules/domains_banking
run_step "Генерируем domains_ipchecker.list" rules/domains_ipchecker
run_step "Генерируем custom-proxy.list" rules/custom-proxy

#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

filter=${1:-all}
case "$filter" in
    all|matrix|rss2|atom1|rss1|json|opml|real) ;;
    *) echo "Usage: $0 [all|matrix|rss2|atom1|rss1|json|opml|real]" >&2; exit 2 ;;
esac
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
blood build feedkit.bench.main --release -o "$tmp/bench" >&2
export LC_ALL=C

run_case() {
    local row
    row=$("$tmp/bench" "$@")
    awk -F '\t' 'NF != 6 || $5 <= 0 { exit 1 }
        { printf "%s\t%s\t%s\t%s\t%.4f\t%.2f\t%.0f\t%s\n", $1, $2, $3, $4, $5/1e6, $4*1e3/$5, $2*1e9/$5, $6 }' <<<"$row"
}

parse_cases() {
    local label=$1 format=$2 count=$3 input=$4 mode
    run_case "$label" "$format" "$count" all "$input"
    if [[ $format != json && $format != opml ]]; then
        run_case "$label" "$format" "$count" base "$input"
    fi
    if [[ $format != json ]]; then
        for mode in chunk256 chunk4096 chunk65536; do
            run_case "$label" "$format" "$count" "$mode" "$input"
        done
    fi
}

printf 'feed\tentries\toperation\tbytes\tmedian_ms\tMB/s\tentries/s\tpeak_KiB\n'
for count in 1000 10000 100000 1000000; do
    for format in rss2 atom1 rss1 json opml; do
        if [[ $filter == matrix ]]; then
            "$tmp/bench" "$format" "$format" "$count" prepare "$tmp/input"
            run_case "$format" "$format" "$count" all "$tmp/input"
            continue
        fi
        if [[ $filter != all && $filter != "$format" ]]; then continue; fi
        run_case "$format" "$format" "$count" generate "$tmp/input"
        parse_cases "$format" "$format" "$count" "$tmp/input"
    done
done
if [[ $filter == all || $filter == real ]]; then
    parse_cases techcrunch rss2 20 test/fixtures/rss2_techcrunch.rss
    parse_cases jovem_nerd rss2 3000 test/fixtures/rss2_jovem_nerd.rss
fi

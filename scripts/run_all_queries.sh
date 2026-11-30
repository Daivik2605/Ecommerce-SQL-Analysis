#!/usr/bin/env bash
# Runs every analysis query against the olist database and saves the output,
# so you can check nothing broke after a change.
# Usage (from the project root):   ./scripts/run_all_queries.sh [database_name]
DB="${1:-olist}"
OUT="query_results.txt"
: > "$OUT"
fail=0
while IFS= read -r -d '' f; do
	echo "#### $f" >> "$OUT"
	if ! psql -d "$DB" -X -q -v ON_ERROR_STOP=1 -P pager=off -f "$f" >> "$OUT" 2>&1; then
		echo "FAILED: $f"; fail=1
	fi
done < <(find "queries/Data Exploration" "queries/Data Analysis" -name '*.sql' -print0 | sort -z)
[ $fail -eq 0 ] && echo "All queries ran. Results in $OUT" || echo "Some queries failed - see $OUT"

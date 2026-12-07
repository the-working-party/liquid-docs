#!/usr/bin/env bash
# Prints a markdown report of the Shopify liquid objects that were added to or removed from
# src/shopify_liquid_objects.rs compared to the last commit.
#
# Run the updater first, `make shopify` does both. The daily workflow uses this output as its PR body.
set -euo pipefail

cd "$(dirname "$0")/.."
file="src/shopify_liquid_objects.rs"

if git diff --quiet HEAD -- "$file"; then
	echo "No changes to the Shopify liquid objects."
	exit 0
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# Every object is a quoted string in the generated array, so this lists them one per line
list_objects() {
	{ grep -o '"[^"]*"' || true; } | tr -d '"' | LC_ALL=C sort -u
}
git show "HEAD:$file" | list_objects > "$tmp/old"
list_objects < "$file" > "$tmp/new"
LC_ALL=C comm -13 "$tmp/old" "$tmp/new" > "$tmp/added"
LC_ALL=C comm -23 "$tmp/old" "$tmp/new" > "$tmp/removed"

# Markdown heading with a count, then one bullet per object
section() {
	echo "## $1 ($(wc -l < "$2" | tr -d ' '))"
	if [ -s "$2" ]; then
		sed 's/.*/- `&`/' "$2"
	else
		echo "_None_"
	fi
	echo
}

echo "Automated update of Shopify liquid objects from upstream"
echo "[Shopify/theme-liquid-docs](https://raw.githubusercontent.com/Shopify/theme-liquid-docs/main/data/objects.json) repo."
echo
section "Added" "$tmp/added"
section "Removed" "$tmp/removed"

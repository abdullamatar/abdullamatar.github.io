#!/usr/bin/env bash

set -euo pipefail

POSTS_DIR="$(cd "$(dirname "$0")/posts" && pwd)"
JSON_FILE="$POSTS_DIR/posts.json"

usage() {
    echo "Usage: $0 <title> <description>"
    echo ""
    echo "Example:"
    echo "  $0 \"My New Post\" \"A short description for the listing.\""
    exit 1
}

[ $# -lt 2 ] && usage

TITLE="$1"
DESC="$2"
DATE="$(date +%Y-%m-%d)"

# title -> slug: lowercase, spaces to hyphens, strip non-alphanumeric
SLUG="$(echo "$TITLE" | tr '[:upper:]' '[:lower:]' | tr ' ' '-' | tr -cd 'a-z0-9-')"

MD_FILE="$POSTS_DIR/$SLUG.md"

if [ -f "$MD_FILE" ]; then
    echo "Error: $MD_FILE already exists."
    exit 1
fi

# Create the markdown file
printf "# %s\n" "$TITLE" > "$MD_FILE"

# Add entry to posts.json (prepend to array so newest is first)
TMP="$(mktemp)"
jq --arg slug "$SLUG" \
   --arg title "$TITLE" \
   --arg date "$DATE" \
   --arg desc "$DESC" \
   '[{ slug: $slug, title: $title, date: $date, description: $desc }] + .' \
   "$JSON_FILE" > "$TMP" && mv "$TMP" "$JSON_FILE"

echo "Created $MD_FILE"
echo "Updated $JSON_FILE"
echo ""
echo "Entry added:"
jq '.[0]' "$JSON_FILE"

#!/bin/bash

set -e

OUTDIR="/Users/user/Desktop/Jekyll-Hyde-website/out"
SNAPSHOT="/Users/user/Desktop/Jekyll-Hyde-website/.deploy-snapshot"
DELTAZIP="/Users/user/Desktop/jekyll-hyde-delta.zip"
FULLZIP="/Users/user/Desktop/jekyll-hyde-deploy.zip"

echo "▶ Building..."
cd /Users/user/Desktop/Jekyll-Hyde-website
node_modules/.bin/next build

echo ""

# No snapshot yet — create full zip for first deployment
if [ ! -d "$SNAPSHOT" ]; then
    echo "⚠ No snapshot found — creating full zip for initial deployment."
    rm -f "$FULLZIP"
    cd "$OUTDIR" && zip -r "$FULLZIP" . -q
    echo "✓ Full zip ready: jekyll-hyde-deploy.zip ($(du -sh "$FULLZIP" | cut -f1))"
    echo ""
    echo "After confirming deployment succeeded, run: ./deploy.sh --save"
    exit 0
fi

# Save snapshot (run after confirming a successful deployment)
if [ "$1" == "--save" ]; then
    echo "▶ Saving deployment snapshot..."
    rm -rf "$SNAPSHOT"
    cp -r "$OUTDIR" "$SNAPSHOT"
    echo "✓ Snapshot saved."
    exit 0
fi

# Find new or changed files
echo "▶ Comparing with last deployment..."
TMPFILE=$(mktemp)

cd "$OUTDIR"
find . -type f | while read -r f; do
    snapshot_file="$SNAPSHOT/$f"
    if [ ! -f "$snapshot_file" ]; then
        echo "$f"
    elif ! cmp -s "$f" "$snapshot_file" 2>/dev/null; then
        echo "$f"
    fi
done > "$TMPFILE"

COUNT=$(wc -l < "$TMPFILE" | tr -d ' ')

if [ "$COUNT" -eq 0 ]; then
    echo "✓ Nothing changed since last deployment."
    rm "$TMPFILE"
    exit 0
fi

echo "✓ $COUNT file(s) changed:"
cat "$TMPFILE" | sed 's/^/   /'

# Create delta zip
rm -f "$DELTAZIP"
zip -r "$DELTAZIP" -@ < "$TMPFILE" -q
rm "$TMPFILE"

echo ""
echo "✓ Delta zip ready: jekyll-hyde-delta.zip ($(du -sh "$DELTAZIP" | cut -f1))"
echo ""
echo "Upload and extract jekyll-hyde-delta.zip to public_html (no need to delete anything)."
echo "After confirming deployment succeeded, run: ./deploy.sh --save"

#!/bin/sh
set -eu

writing=${1:-../writing}

# Validate both source directories before replacing disposable content.
for section in articles papers; do
    test -d "$writing/$section" || {
        printf 'Missing writing directory: %s\n' "$writing/$section" >&2
        exit 1
    }
done

rm -rf .build/content
for section in articles papers; do
    mkdir -p ".build/content/$section"
    for source in "$writing/$section/"*.md; do
        test -f "$source" || continue
        # Escape the first Markdown heading as a TOML basic string.
        title=$(sed -n '1s/^# //p' "$source" | sed 's/\\/\\\\/g; s/"/\\"/g')
        test -n "$title" || {
            printf 'Expected a first-line H1 heading: %s\n' "$source" >&2
            exit 1
        }
        # Use the source commit date for RSS, not an invented publication date.
        date=$(git -C "$writing" log -1 --format=%cI -- "$section/${source##*/}")
        test -n "$date" || date=$(git -C "$writing" log -1 --format=%cI)
        test -n "$date" || {
            printf 'No source commit date available: %s\n' "$source" >&2
            exit 1
        }
        {
            printf '+++\ntitle = "%s"\ndate = %s\n+++\n\n' "$title" "$date"
            cat "$source"
        } > ".build/content/$section/${source##*/}"
    done
done

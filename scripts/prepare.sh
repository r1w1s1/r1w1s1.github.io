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

test -f "$writing/TEXT-MANIFEST.md" || {
    printf 'Missing writing document: %s\n' "$writing/TEXT-MANIFEST.md" >&2
    exit 1
}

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
        # Use source history, or file modification time for uncommitted documents.
        date=$(git -C "$writing" log -1 --format=%cI -- "$section/${source##*/}")
        test -n "$date" || date=$(date --iso-8601=seconds --reference="$source")
        {
            printf '+++\ntitle = "%s"\ndate = %s\n+++\n\n' "$title" "$date"
            cat "$source"
        } > ".build/content/$section/${source##*/}"
    done
done

# Render the manifesto without including it in page listings or RSS.
{
    printf '+++\ntitle = "TEXT-MANIFEST"\nurl = "/text-manifest/"\noutputs = ["HTML"]\n[build]\nlist = "never"\nrender = "always"\n+++\n\n'
    cat "$writing/TEXT-MANIFEST.md"
} > .build/content/text-manifest.md

# Include site-owned pages alongside the generated writing content.
cp -R content/. .build/content/

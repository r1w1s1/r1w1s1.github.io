#!/bin/sh
set -eu

cd "$(dirname "$0")/.."
writing=$(cd "${1:-../writing}" && pwd -P)

fail() { printf '%s\n' "$*" >&2; exit 1; }
require_clean() {
    test -z "$(git -C "$1" status --porcelain --untracked-files=all)" ||
        fail "Repository is not clean: $1"
}

website=$(git rev-parse --show-toplevel)
test "$(git -C "$writing" rev-parse --show-toplevel)" = "$writing" ||
    fail 'WRITING must point to the root of the content repository.'
test "$writing" != "$website" || fail 'The two repositories must be independent.'
test "$(git branch --show-current)" = master || fail 'Publish from master.'
require_clean "$website"
require_clean "$writing"
for url in "$(git remote get-url origin)" "$(git remote get-url --push origin)"; do
    case "$url" in
        git@github.com:* | ssh://git@github.com/*) ;;
        *) fail 'origin must use SSH for both fetch and push.' ;;
    esac
done
website_commit=$(git rev-parse HEAD)
writing_commit=$(git -C "$writing" rev-parse HEAD)

make clean
make build WRITING="$writing"
require_clean "$website"
require_clean "$writing"
test "$(git rev-parse HEAD)" = "$website_commit" || fail 'Website changed during build.'
test "$(git -C "$writing" rev-parse HEAD)" = "$writing_commit" ||
    fail 'Writing changed during build.'

# Distinguish an absent branch (exit 2) from an authentication/network failure.
remote_exists=false
if git ls-remote --exit-code --heads origin refs/heads/gh-pages; then
    remote_exists=true
    git fetch origin refs/heads/gh-pages:refs/remotes/origin/gh-pages
else
    status=$?
    test "$status" -eq 2 || exit "$status"
fi

tmp=$(mktemp -d "${TMPDIR:-/tmp}/writings-publish.XXXXXX")
worktree="$tmp/site"
cleanup() {
    if test -e "$worktree"; then
        if ! git worktree remove "$worktree"; then
            printf 'Worktree preserved for recovery: %s\n' "$worktree" >&2
            return
        fi
    fi
    rmdir "$tmp"
}
trap cleanup EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM

if git show-ref --verify --quiet refs/heads/gh-pages; then
    git worktree add "$worktree" gh-pages
elif "$remote_exists"; then
    git worktree add --track -b gh-pages "$worktree" origin/gh-pages
else
    git worktree add --orphan -b gh-pages "$worktree"
fi
if "$remote_exists"; then
    git -C "$worktree" merge --ff-only origin/gh-pages
fi

# The worktree contains only published files; never touch the source checkout.
git -C "$worktree" rm -r --quiet --ignore-unmatch -- .
cp -R public/. "$worktree/"
: > "$worktree/.nojekyll"
git -C "$worktree" add --all
if git -C "$worktree" diff --cached --quiet; then
    printf 'Published files are unchanged.\n'
else
    git -C "$worktree" commit -m 'Publish website' \
        -m "Website: $website_commit
Writing: $writing_commit"
fi
git -C "$worktree" push -u origin gh-pages

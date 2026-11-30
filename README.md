# ~/writings

A minimal personal website for Ricardson Williams. Hugo generates static HTML
with local templates and CSS: no theme, JavaScript, images, external fonts, or
CSS framework.

## Architecture

Keep the two independent Git repositories next to each other:

```text
personal/
├── writing/                  # Markdown source of truth
│   ├── articles/*.md
│   └── papers/*.md
└── r1w1s1.github.io/          # Website configuration and presentation
    ├── Makefile
    ├── hugo.toml
    ├── shell.nix
    ├── nix/nixpkgs.nix
    ├── scripts/prepare.sh
    ├── layouts/
    │   ├── baseof.html        # Shared HTML document
    │   ├── home.html          # Landing page and document links
    │   └── single.html        # Document body and home link
    └── static/style.css
```

Clone with SSH if needed:

```sh
git clone git@github.com:r1w1s1/writing.git
git clone git@github.com:r1w1s1/r1w1s1.github.io.git
```

There is no submodule and no automatic fetch or pull. Builds read the local
`writing` checkout, including uncommitted edits, without modifying it. Markdown
copies and generated output are never committed to the website repository.

## Nix environment

Install Nix separately, then run `nix-shell` from the website directory. No
flakes or system configuration changes are required. The first invocation may
download packages into the Nix store.

`shell.nix` supplies Hugo 0.170.0, GNU Make, minimal Git, GNU coreutils, and GNU
sed. Hugo handles Markdown, RSS, and sitemap generation without extra tools.
Normal `nix-shell` also retains host tools such as SSH for Git operations.

`nix/nixpkgs.nix` pins the entire package set, independently of channels:

- Revision: `e713fda5ec9fad59317d86214b1ee646a11896ea`
- Unpacked SHA-256: `sha256-OKvZpNQnLc24N/vuklyiHDYmFT4ZQRb5b3Rovh1/Hkg=`

To update dependencies, choose a Nixpkgs revision, calculate its unpacked hash
with `nix-prefetch-url --unpack URL`, update both values in `nix/nixpkgs.nix`,
and rerun the checks below. Never update only the URL.

## Content preparation

`scripts/prepare.sh` checks that both source directories exist, replaces the
disposable `.build/content/` directory, and reads flat `*.md` files from
`articles/` and `papers/`.

Each document must start on its first line with `# Title`, without existing
front matter. The script prepends TOML metadata to the generated copy:

- `title`: the first heading, with quotes and backslashes escaped.
- `date`: the most recent commit date for that source file. For a new,
  uncommitted file, it falls back to the latest repository commit date.

This date supports the native RSS feed; it is not a claim about the document's
original publication date. The original Markdown body is copied unchanged,
including its heading. The source must be a Git repository with at least one
commit. The script does not recurse into nested directories.

## Build, preview, and clean

Run commands from `r1w1s1.github.io/`:

```sh
nix-shell
make build       # Generate production files in public/
make preview     # http://127.0.0.1:1313/; Ctrl+C stops the server
make clean       # Remove .build/, public/, and .hugo_build.lock
```

For a different source location:

```sh
make build WRITING=/absolute/path/to/writing
```

`make prepare` only refreshes the staged content. The preview watches staged
content, templates, and CSS, not the original sibling repository. After editing
`writing`, run `make prepare` in another terminal or restart `make preview`;
refresh the browser manually. Live reload is disabled to avoid injected
JavaScript. Stop the preview before cleaning or building production output.

Build artifacts are ignored by Git:

- `.build/`: staged Markdown, cache, and generated resources.
- `public/`: generated HTML, CSS, RSS, and sitemap.
- `.hugo_build.lock`: Hugo's build lock.

The public URLs are `/articles/<filename-without-extension>/` and
`/papers/<filename-without-extension>/`. The homepage lists documents by title.
RSS is `/index.xml`; the sitemap is `/sitemap.xml`.

## Adding or editing documents

1. Add or edit a flat Markdown file in `writing/articles/` or `writing/papers/`.
   Start with `# Title`; do not add Hugo front matter to the original document.
2. Keep existing filenames to preserve URLs. For links between documents, use
   the public paths above rather than `.md` filenames.
3. Preview the website and check the title, body, and links.
4. Commit and push the content changes in `writing` using its SSH remote.
5. Rebuild the website after the content commit so RSS metadata is refreshed.
   Check `public/index.html`, all document pages, `public/index.xml`, and
   `public/sitemap.xml`.

For reproducible output, use the same website commit, `writing` commit, and
pinned Nixpkgs revision. Record both repository commits when publishing.
Website changes belong in this repository; document changes belong in `writing`.

## Publication strategy (not configured yet)

`master` stores website sources. A separate `gh-pages` branch will contain only
the contents of a fresh production `public/` build, never the source repository
or `.build/`. The intended public address is `https://r1w1s1.github.io/`, already
set as `baseURL` in `hugo.toml`.

When publication is explicitly enabled:

1. Stop the preview and run `make clean && make build`.
2. Review the generated files and links.
3. Use a separate Git worktree for `gh-pages`, replace its published content
   with the contents of `public/`, and include an empty `.nojekyll` file to
   disable Jekyll processing. Do not copy into the website source root.
4. Commit and push that branch via SSH.
5. Configure GitHub Pages to deploy from the root of `gh-pages`.

Repeat the production build and publication steps after content updates.
Pushing `writing` or website `master` alone does not publish the website.
There is currently no deployment target, workflow, or automatic publication.

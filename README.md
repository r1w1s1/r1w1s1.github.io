# ~/writings

Ricardson Williams's minimal personal website, built with Hugo and local HTML/CSS.
No themes, JavaScript, frameworks, or external fonts.

## Architecture

Two independent repositories, kept side by side:

```text
personal/
├── writing/              # Markdown documents in articles/ and papers/
└── r1w1s1.github.io/      # Hugo configuration, templates, and CSS
```

Builds read `../writing` without modifying it. Site-owned pages, such as
`/machines/`, live in `content/` and are copied alongside the generated writing
content during preparation. Generated content is ignored by Git.

## Setup

Requires Nix and Git with SSH access to GitHub.

```sh
git clone git@github.com:r1w1s1/writing.git
git clone git@github.com:r1w1s1/r1w1s1.github.io.git
cd r1w1s1.github.io
nix-shell
```

`shell.nix` provides Hugo and build tools through pinned Nixpkgs, without flakes.

## Usage

Run inside the Nix shell, from the website directory:

```sh
make build       # Generate public/
make preview     # Serve http://127.0.0.1:1313/; Ctrl+C to stop
make prepare     # Refresh documents after editing writing
make publish     # Build and push the static site to gh-pages via SSH
make clean       # Remove generated files
```

Refresh the browser manually after changes. Stop the preview before building or
cleaning. Override the source path with `make build WRITING=/path/to/writing`.

## Documents

1. Add or edit a `.md` file directly in `writing/articles/` or `writing/papers/`.
2. Start the first line with `# Title`; do not add Hugo front matter.
3. Run `make prepare` or restart the preview to review changes.
4. Commit and push changes in `writing`, then rebuild the website.

Keep filenames stable to preserve URLs. Link to documents using
`/articles/<filename>/` or `/papers/<filename>/`, without the `.md` extension.

For an article linking to `images/example.svg`, copy that asset unchanged into
`static/articles/<filename>/images/`. Hugo serves it alongside the article URL,
so the relative link works in both repositories. Copy companion formats there
as needed; keep website assets synchronized with the writing originals.

## Publishing

Commit and push changes in both repositories, stop the preview, then run
`make publish`. Both working trees must be clean, and the website must be on
`master` with an SSH `origin`.

The target builds production output and uses a separate temporary Git worktree
to commit only the static files and `.nojekyll` to `gh-pages`. It pushes without
force and removes the worktree on success; unchanged output creates no commit.
If a worktree is preserved after a failure, its location is printed for recovery.

GitHub Pages serves the root of `gh-pages` at <https://r1w1s1.github.io/>.
Pushing `master` alone does not update the public site. Deployment may take a
few minutes after `make publish`.

## Feeds

Hugo generates these automatically:

- RSS: `/index.xml`
- Sitemap: `/sitemap.xml`

RSS dates reflect source commit dates, not original publication dates. Documents
without commit history use their source file modification time until committed.

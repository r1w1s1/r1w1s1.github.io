# ~/writings

Ricardson Williams's minimal personal website, built with Hugo and local HTML/CSS.
No themes, JavaScript, frameworks, images, or external fonts.

## Architecture

Two independent repositories, kept side by side:

```text
personal/
├── writing/              # Markdown documents in articles/ and papers/
└── r1w1s1.github.io/      # Hugo configuration, templates, and CSS
```

Builds read `../writing` without modifying it. Generated content is ignored by Git.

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

## Publication

`master` contains website sources. The future `gh-pages` branch will contain only
the generated site from `public/`, served at <https://r1w1s1.github.io/>.

GitHub Pages and deployment are not configured yet. Pushing either repository's
`master` branch does not publish the website.

## Feeds

Hugo generates these automatically:

- RSS: `/index.xml`
- Sitemap: `/sitemap.xml`

RSS dates reflect source commit dates, not original publication dates.

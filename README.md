# GitHub PHP + Node Images

Docker images for CI/CD jobs with PHP, Node.js, and LLM CLIs (Codex, Claude Code, Qwen Code), plus the GitHub and GitLab CLIs. Images are built and published to GitHub Container Registry by `.github/workflows/php-node-images.yml`.

## Image tags (GHCR)
- Built for PHP `8.3`, `8.4`, `8.5` with Node `22`.
- Main tag pattern: `ghcr.io/<owner>/php-node:php<PHP>-node22` (example: `ghcr.io/acme/php-node:php8.4-node22`).
- From `main`, convenience tags are pushed as `ghcr.io/<owner>/php-node:<PHP>` for each PHP line, and `ghcr.io/<owner>/php-node:latest` only for the default PHP `8.4`.
- Replace `<owner>` with your GitHub user or organization. Authenticate with `docker login ghcr.io` when pulling from private repositories.

## What's inside
- PHP CLI (Debian Bookworm) with Composer
- Node.js `22`
- LLM CLIs: `codex-cli`, `@anthropic-ai/claude-code`, `@qwen-code/qwen-code`
- Git hosting CLIs: `glab`, `gh`
- Utilities: `git`, `jq`, `python3/pip`, `curl`, `zip/unzip`
- Working directory: `/workspace`
- Build args: `PHP_VERSION`, `NODE_MAJOR`, `CODEX_VERSION`, `CLAUDE_VERSION`, `QWEN_VERSION` (use them to pin versions, e.g., `--build-arg CODEX_VERSION=0.56.0`)

## Automation (GitHub Actions)
- Workflow: `.github/workflows/php-node-images.yml`
- Trigger: push to `main`, `develop`, or `feature/**` touching `images/php-node/**` or the workflow file.
- Matrix: PHP `8.3`, `8.4`, `8.5`; Node major `22`.
- Convenience tags are only pushed from `main`; `latest` follows the default PHP version set in the workflow (`8.4`).

## Local build

```bash
# Local tags:
./build.sh php-node 8.3 22

# Tag directly for GHCR (login first if you want to push):
./build.sh ghcr.io/<owner>/php-node 8.4 22
# Produces: ...:local, ...:php8.4-node22-local, ...:php8.4-node22-<sha>
```
- The build context is resolved from `images/<image-dir>` where `<image-dir>` is the last path segment of the image name (e.g., `php-node`).

## Use in GitHub Actions (GHCR)

```yaml
jobs:
  lint:
    runs-on: ubuntu-latest
    container:
      image: ghcr.io/<owner>/php-node:php8.4-node22
      env:
        CODEX_API_KEY: ${{ secrets.CODEX_API_KEY }}
        ANTHROPIC_API_KEY: ${{ secrets.ANTHROPIC_API_KEY }}
        QWEN_API_KEY: ${{ secrets.QWEN_API_KEY }}
        GLAB_TOKEN: ${{ secrets.GLAB_TOKEN }}
        GH_TOKEN: ${{ secrets.GH_TOKEN }}
    steps:
      - uses: actions/checkout@v4
      - run: |
          php -v
          node -v
          codex --help
```

## API tokens for AI CLIs

- Codex: `CODEX_API_KEY` (or `CODEX_TOKEN`, if supported by the CLI)
- Claude Code: `ANTHROPIC_API_KEY`
- Qwen Code: `QWEN_API_KEY` (with DashScope keys you can also set `DASHSCOPE_API_KEY`)
- Store as secrets/variables in CI and pass them as env vars as shown above; the CLIs read directly from the environment.

## Tokens for Git CLIs

- GitLab CLI: `GLAB_TOKEN` (optionally `GITLAB_HOST` for self-managed instances)
- GitHub CLI: `GH_TOKEN` (GitHub Actions often provides `GITHUB_TOKEN`; mirror it as `GH_TOKEN`, optionally `GH_HOST` for Enterprise)
- Keep tokens out of the repository; inject via GitHub Actions secrets or CI variables.

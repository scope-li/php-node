#!/usr/bin/env bash
set -euo pipefail

# ---------------------------------------------------------------------------------------
# Usage:
#   ./build.sh <image-name-or-repo> <php-version> <node-major>
#
# Examples:
#   ./build.sh php-node 8.3 22
#   ./build.sh ghcr.io/<org-or-user>/php-node 8.4 22
#
# Expected layout:
#   images/<image-dir>/Dockerfile
#   (the last path segment of the image name is used as <image-dir>)
#   Dockerfile uses build args: PHP_VERSION, NODE_MAJOR
# ---------------------------------------------------------------------------------------

if [ $# -ne 3 ]; then
  echo "Usage: $0 <image-name-or-repo> <php-version> <node-major>"
  echo "Example: $0 php-node 8.3 22"
  exit 1
fi

IMAGE_NAME="$1"
PHP_VERSION="$2"
NODE_MAJOR="$3"

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
IMAGE_DIR="${IMAGE_NAME##*/}"
CONTEXT="$ROOT_DIR/images/$IMAGE_DIR"

if [ ! -d "$CONTEXT" ]; then
  echo "ERROR: Image directory not found: $CONTEXT"
  exit 1
fi

if [ ! -f "$CONTEXT/Dockerfile" ]; then
  echo "ERROR: Dockerfile missing in: $CONTEXT"
  exit 1
fi

# Short commit SHA (if we are inside a Git repo)
if git rev-parse --short HEAD >/dev/null 2>&1; then
  TAG_SHA="$(git rev-parse --short HEAD)"
else
  TAG_SHA="local"
fi

# Tags:
# - base: <image>:local
# - variant: <image>:php8.3-node22-local
# - variant+SHA: <image>:php8.3-node22-<sha>
BASE_TAG="${IMAGE_NAME}:local"
VARIANT_TAG="${IMAGE_NAME}:php${PHP_VERSION}-node${NODE_MAJOR}-local"
VARIANT_SHA_TAG="${IMAGE_NAME}:php${PHP_VERSION}-node${NODE_MAJOR}-${TAG_SHA}"

echo "--------------------------------------------------------------------------------"
echo "Building image:"
echo "  Name:             $IMAGE_NAME"
echo "  Context:          $CONTEXT"
echo "  PHP version:      $PHP_VERSION"
echo "  Node major:       $NODE_MAJOR"
echo "  Tag (local):      $BASE_TAG"
echo "  Tag (variant):    $VARIANT_TAG"
echo "  Tag (variant+SHA):$VARIANT_SHA_TAG"
echo "--------------------------------------------------------------------------------"

docker build \
  --build-arg PHP_VERSION="$PHP_VERSION" \
  --build-arg NODE_MAJOR="$NODE_MAJOR" \
  -t "$BASE_TAG" \
  "$CONTEXT"

docker tag "$BASE_TAG" "$VARIANT_TAG"
docker tag "$BASE_TAG" "$VARIANT_SHA_TAG"

echo
echo "==> Build complete. Test with:"
echo "    docker run --rm -it $BASE_TAG bash"
echo "    docker run --rm -it $VARIANT_TAG bash"
echo "    docker run --rm -it $VARIANT_SHA_TAG bash"
echo

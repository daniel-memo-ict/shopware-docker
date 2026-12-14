#!/usr/bin/env bash

shift

PHP_VERSION="${PHP_VERSION//\./}"
SUFFIX=""

if [[ $XDEBUG_ENABLE == "xdebug" ]]; then
  SUFFIX="-xdebug"
fi

if [ -n "$1" ]; then
  while (($#)); do
    case $1 in
    --php-version|--php)
      shift
      PHP_VERSION="${1//\./}"
      ;;
    --php-version=*|--php=*)
      PHP_VERSION="${1#*=}"
      PHP_VERSION="${PHP_VERSION//\./}"
      ;;
    --xdebug)
      SUFFIX="-xdebug"
      ;;
    *)
      break
      ;;
    esac

    shift
  done
fi

CONTAINER_NAME="shopware-docker-cli-$PHP_VERSION$SUFFIX"
IMAGE_NAME="ghcr.io/daniel-memo-ict/shopware-docker/cli:php$PHP_VERSION$SUFFIX"
CMD=("${@:-bash}")

if [ "$(docker ps -q -f name=^/${CONTAINER_NAME}$)" ]; then
  docker exec -it -w "/var/www/html" "$CONTAINER_NAME" "${CMD[@]}"
else
  docker run \
    --name="$CONTAINER_NAME" \
    --rm \
    -it \
    -w "/var/www/html" \
    --env-file="${REALDIR}/docker.env" \
    --env-file="${REALDIR}/.env.dist" \
    --env=file=~/.config/swdc/env \
    --network shopware-docker_default \
    -v shopware-docker_nvm_cache:/nvm \
    -v shopware-docker_tool_cache:/tmp/swdc-tool-cache \
    -v "$CODE_DIRECTORY:/var/www/html/" \
    -v "${REALDIR}:/opt/swdc" \
    -v "/.config/swdc/:/swdc-cfg" \
    "$IMAGE_NAME" "${CMD[@]}"
fi
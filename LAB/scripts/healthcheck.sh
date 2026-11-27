#!/bin/sh
set -eu
for url in http://localhost:8081 http://localhost:3000 http://localhost:8082; do
  if curl --fail --silent --show-error --max-time 5 "$url" >/dev/null; then
    printf "OK %s\n" "$url"
  else
    printf "NOT READY %s\n" "$url"
  fi
done

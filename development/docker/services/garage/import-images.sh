#!/bin/sh
set -eu

aws configure set default.s3.addressing_style path

attempt=0
until aws s3api head-bucket --bucket "$GARAGE_BUCKET" --endpoint-url "$GARAGE_ENDPOINT" >/dev/null 2>&1; do
  attempt=$((attempt + 1))
  if [ "$attempt" -ge 30 ]; then
    echo "Garage bucket '$GARAGE_BUCKET' was not available after 60 seconds." >&2
    exit 1
  fi
  sleep 2
done

aws s3api put-bucket-website \
  --bucket "$GARAGE_BUCKET" \
  --website-configuration '{"IndexDocument":{"Suffix":"index.html"}}' \
  --endpoint-url "$GARAGE_ENDPOINT"

aws s3 sync /images "s3://$GARAGE_BUCKET/" \
  --endpoint-url "$GARAGE_ENDPOINT" \
  --only-show-errors

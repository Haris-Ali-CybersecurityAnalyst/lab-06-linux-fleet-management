#!/bin/bash

if curl --fail --silent --max-time 5 \
    http://127.0.0.1:8080/health >/dev/null; then
    echo "HEALTHCHECK: PASS"
    exit 0
else
    echo "HEALTHCHECK: FAIL"
    exit 1
fi

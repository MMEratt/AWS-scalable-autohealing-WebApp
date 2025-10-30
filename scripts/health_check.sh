#!/usr/bin/env bash
set -euo pipefail
curl -s -o /dev/null -w "%{http_code}\n" http://localhost/ | grep -qE "200|3.."

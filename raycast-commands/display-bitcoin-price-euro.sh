#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Bitcoin Price
# @raycast.mode inline
# @raycast.refreshTime 1h
# @raycast.packageName Dashboard

# Optional parameters:
# @raycast.description Get current Bitcoin price in EUR from Kraken.
# @raycast.icon images/bitcoin.png

set -o pipefail

API_URL="https://api.kraken.com/0/public/Ticker?pair=XBTEUR"

if [[ -z "${API_URL:-}" ]] || ! command -v python3 >/dev/null 2>&1; then
    printf 'Configuration invalide ou Python 3 absent\n'
    exit 1
fi

if ! price=$(
    curl --fail --silent --show-error \
        --connect-timeout 5 \
        --max-time 15 \
        "$API_URL" 2>/dev/null |
    python3 -c '
import json
import sys
from decimal import Decimal

try:
    data = json.load(sys.stdin)
    if data.get("error"):
        raise ValueError("API error")

    ticker = next(iter(data["result"].values()))
    price = Decimal(ticker["c"][0])

    if not price.is_finite() or price <= 0:
        raise ValueError("Invalid price")

    print(f"{int(price):,}".replace(",", " "))
except (ValueError, KeyError, TypeError, IndexError, StopIteration, ArithmeticError):
    sys.exit(1)
'
); then
    printf 'Prix indisponible\n'
    exit 1
fi

printf '%s €\n' "$price"

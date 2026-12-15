#!/bin/bash
set -euo pipefail
# The UXP module-order check passes a relative DLL name.
"$XP_DUMPBIN" "$@" | tr -d '\r'

#!/usr/bin/env bash
set -euo pipefail

ROOT="/mnt/d/dorahack/stellar/zkauction"
STELLARBB="/home/enzo95/.bb/bin/bb"
STELLAR="/home/enzo95/.local/bin/stellar"
SOURCE="${SOURCE:-zkauction-deployer-$(date +%s)}"
NETWORK="testnet"
WASM_PATH="contracts/auction/target/wasm32v1-none/release/auction.wasm"

cd "$ROOT"

if ! "$STELLAR" keys address "$SOURCE" >/dev/null 2>&1; then
  echo "Generating/funding throwaway testnet identity: $SOURCE"
  "$STELLAR" keys generate "$SOURCE" --fund --network "$NETWORK" >/dev/null
fi

ADMIN="$("$STELLAR" keys address "$SOURCE")"
VK_PATH="circuits/auction_settle/target/vk"

echo "ADMIN=$ADMIN"
echo "VK_PATH=$VK_PATH"
echo "VK_BYTES=$(wc -c < "$VK_PATH")"
echo "WASM_PATH=$WASM_PATH"

"$STELLAR" contract deploy \
  --wasm "$WASM_PATH" \
  --source "$SOURCE" \
  --network "$NETWORK" \
  -- \
  --admin "$ADMIN" \
  --vk_bytes-file-path "$VK_PATH"

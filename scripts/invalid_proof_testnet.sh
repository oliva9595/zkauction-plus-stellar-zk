#!/usr/bin/env bash
set -euo pipefail

ROOT="/mnt/d/dorahack/stellar/zkauction"
STELLAR="/home/enzo95/.local/bin/stellar"
NETWORK="testnet"
SOURCE="${SOURCE:?Set SOURCE to the throwaway testnet identity used for deployment}"
AUCTION_CONTRACT_ID="${AUCTION_CONTRACT_ID:?Set AUCTION_CONTRACT_ID to a real-verifier contract id}"
TOKEN_ID="CDLZFC3SYJYDZT7K67VZ75HPJVIEUVNIXF47ZG2FB2RMQQVU2HHGCYSC"

cd "$ROOT"

SELLER="$("$STELLAR" keys address "$SOURCE")"
DEADLINE="$(($(date +%s) + 8))"
PARAMS_PATH="/tmp/zkauction-invalid-proof-params.json"

jq -n \
  --arg seller "$SELLER" \
  --arg token "$TOKEN_ID" \
  --argjson deadline "$DEADLINE" \
  '{seller: $seller, token: $token, reserve_price: 10, deadline: $deadline, second_price: true}' \
  > "$PARAMS_PATH"

echo "Creating short auction for invalid-proof rejection..."
CREATE_OUT="$("$STELLAR" contract invoke \
  --id "$AUCTION_CONTRACT_ID" \
  --source "$SOURCE" \
  --network "$NETWORK" \
  -- \
  create_auction \
  --params-file-path "$PARAMS_PATH")"
echo "$CREATE_OUT"
AUCTION_ID="$(echo "$CREATE_OUT" | tail -n 1 | tr -d '\r')"
echo "AUCTION_ID=$AUCTION_ID"

sleep 12

echo "Closing short auction..."
"$STELLAR" contract invoke \
  --id "$AUCTION_CONTRACT_ID" \
  --source "$SOURCE" \
  --network "$NETWORK" \
  -- \
  close_commit_phase \
  --auction_id "$AUCTION_ID"

BAD_PROOF="$(printf '00%.0s' {1..32})"

echo "Submitting invalid proof; expected result is Error(Contract, #11)."
"$STELLAR" contract invoke \
  --id "$AUCTION_CONTRACT_ID" \
  --source "$SOURCE" \
  --network "$NETWORK" \
  -- \
  settle \
  --auction_id "$AUCTION_ID" \
  --proof "$BAD_PROOF" \
  --winner_index 0 \
  --clearing_price 70

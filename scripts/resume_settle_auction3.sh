#!/usr/bin/env bash
set -euo pipefail

ROOT="/mnt/d/dorahack/stellar/zkauction"
STELLAR="/home/enzo95/.local/bin/stellar"
NARGO="/home/enzo95/.nargo/bin/nargo"
BB="/home/enzo95/.bb/bin/bb"
NETWORK="testnet"
SOURCE="${SOURCE:?Set SOURCE to the throwaway testnet identity used for deployment}"
AUCTION_CONTRACT_ID="${AUCTION_CONTRACT_ID:-CCSUFIHBM54EHMTFCWW67UOTP2LK7AWOOUTQ6TLYI3R72MWCDVZWFXAE}"
TOKEN_ID="CDLZFC3SYJYDZT7K67VZ75HPJVIEUVNIXF47ZG2FB2RMQQVU2HHGCYSC"
AUCTION_ID="${AUCTION_ID:-1}"

cd "$ROOT"

NARGO_VERSION="$("$NARGO" --version | head -n 1)"
BB_VERSION="$("$BB" --version | head -n 1)"
if [[ "$NARGO_VERSION" != *"1.0.0-beta.9"* ]]; then
  echo "Expected nargo 1.0.0-beta.9 for verifier-compatible witnesses, got: $NARGO_VERSION" >&2
  echo "Run: /home/enzo95/.nargo/bin/noirup -v 1.0.0-beta.9" >&2
  exit 1
fi
if [[ "$BB_VERSION" != *"0.87.0"* ]]; then
  echo "Expected bb 0.87.0 for verifier-compatible byte artifacts, got: $BB_VERSION" >&2
  exit 1
fi

echo "Reading contract-packed public inputs for auction $AUCTION_ID..."
PUB_HEX="$("$STELLAR" contract invoke \
  --id "$AUCTION_CONTRACT_ID" \
  --source "$SOURCE" \
  --network "$NETWORK" \
  -- \
  pack_public_inputs_view \
  --auction_id "$AUCTION_ID" \
  --winner_index 1 \
  --clearing_price 70 | tail -n 1 | tr -d '\"\r')"
echo "PUB_HEX_LEN=${#PUB_HEX}"

fields=()
for i in $(seq 0 14); do
  start=$((i * 64))
  fields+=("0x${PUB_HEX:$start:64}")
done

cat > circuits/auction_settle/Prover.toml <<EOF
bids = ["50", "90", "70", "0", "0", "0", "0", "0"]
blindings = ["1", "2", "3", "0", "0", "0", "0", "0"]
active = [true, true, true, false, false, false, false, false]
auction_id = "${fields[0]}"
seller = "${fields[1]}"
token_id = "${fields[2]}"
commitments = ["${fields[3]}", "${fields[4]}", "${fields[5]}", "${fields[6]}", "${fields[7]}", "${fields[8]}", "${fields[9]}", "${fields[10]}"]
reserve_price = "${fields[11]}"
second_price = true
winner_index = "1"
clearing_price = "70"
EOF

echo "Generating Noir witness..."
"$NARGO" execute --program-dir circuits/auction_settle

echo "Generating UltraHonk proof..."
"$BB" prove --scheme ultra_honk --oracle_hash keccak --output_format bytes_and_fields -b circuits/auction_settle/target/auction_settle.json -w circuits/auction_settle/target/auction_settle.gz -o circuits/auction_settle/target/proof_e2e

PROOF_PATH="circuits/auction_settle/target/proof_e2e/proof"
PROOF_HEX="$(xxd -p "$PROOF_PATH" | tr -d '\n')"
echo "PROOF_HEX_LEN=${#PROOF_HEX}"

echo "Settling auction..."
"$STELLAR" contract invoke \
  --id "$AUCTION_CONTRACT_ID" \
  --source "$SOURCE" \
  --network "$NETWORK" \
  -- \
  settle \
  --auction_id "$AUCTION_ID" \
  --proof "$PROOF_HEX" \
  --winner_index 1 \
  --clearing_price 70

echo "Final auction state:"
"$STELLAR" contract invoke --id "$AUCTION_CONTRACT_ID" --source "$SOURCE" --network "$NETWORK" -- get_auction --auction_id "$AUCTION_ID"

echo "Contract token balance:"
"$STELLAR" contract invoke --id "$TOKEN_ID" --source "$SOURCE" --network "$NETWORK" -- balance --id "$AUCTION_CONTRACT_ID"

# zkAuction++

Private sealed-bid auctions and procurement settlement on Stellar, enforced by zero-knowledge proofs.

## Overview

zkAuction++ is a proof-backed sealed-bid auction system for real-world asset sales, private procurement, liquidations, and market-making workflows on Stellar.

Public blockchains make auction settlement transparent, but naive on-chain bidding leaks every bid before the auction closes. Fully off-chain auctions protect bid privacy, but participants must trust an operator to compute the winner, enforce the reserve price, release escrow, and refund losing bidders correctly.

zkAuction++ combines both properties:

- bidders commit sealed bids and escrow funds on Stellar testnet;
- bid amounts, salts, and losing bid values remain private;
- a Noir circuit proves the winner, reserve check, and clearing price;
- a Soroban contract reconstructs the public inputs from on-chain state;
- settlement only succeeds after UltraHonk verification;
- seller payment, winner change, losing-bidder refunds, and final state are executed on-chain.

## Live Demo

- Web demo: https://zkauction.vercel.app
- Contract: `CCSUFIHBM54EHMTFCWW67UOTP2LK7AWOOUTQ6TLYI3R72MWCDVZWFXAE`
- Settlement transaction: `87ea8cb730f3b96df3b5ddfc41b701b4ae3bbb4733f7bf0dd11adb8926be2b21`
- Contract explorer: https://stellar.expert/explorer/testnet/contract/CCSUFIHBM54EHMTFCWW67UOTP2LK7AWOOUTQ6TLYI3R72MWCDVZWFXAE
- Demo video: https://youtu.be/uz0nFrfY1ms

## Current Status

| Area | Status | Evidence |
| --- | --- | --- |
| Soroban auction settlement | Passing | `cargo test --manifest-path contracts/auction/Cargo.toml` |
| Auction settlement circuit | Passing | `circuits/auction_settle` Noir tests |
| Procurement RFQ circuit | Passing | `circuits/procurement_lowest_bid` Noir tests |
| Real-proof testnet settlement | Passing | `evidence/testnet-latest.json` |
| Replay and invalid-proof rejection | Passing | `Error(Contract, #8)` and `Error(Contract, #11)` |
| Web evidence dashboard | Passing | `npm --prefix web run build`, `npm --prefix web run lint`, browser smoke |

The deployed end-to-end flow is the sealed-bid auction. The procurement/RFQ differentiator is implemented as a tested Noir circuit mode and is documented as a circuit-level extension rather than a separately deployed procurement contract.

## Testnet Evidence

Latest real-verifier deployment:

```json
{
  "network": "Stellar Testnet",
  "contract": "CCSUFIHBM54EHMTFCWW67UOTP2LK7AWOOUTQ6TLYI3R72MWCDVZWFXAE",
  "auction_id": 1,
  "status": "Settled",
  "winner": "GAJZHYKTXIKF4DGBTWXEL7UMKTPV7DJ2PGNZ6QYRBDODLD7FQKMCHKJE",
  "clearing_price": 70,
  "bidder_count": 3,
  "contract_token_balance": "0"
}
```

Artifact hashes:

| Artifact | SHA-256 |
| --- | --- |
| Proof | `c9fb7f385bf67712da6604ec37eaba71c88be4da5d69a214122f19dadae21758` |
| Verification key | `a552b981a1b0fc1dedf7b47b0932c6f2d54fea96245ad8f5c75e0cd3515f0539` |
| Public inputs | `31812dfed485f8433313b646c17eab6c7f80c56e9e0872335d940702119d6aaf` |

Transaction trail:

| Step | Transaction |
| --- | --- |
| Deploy contract | `ba4983035ba4fe10269ebf310ab27fbe7a5176f8f2ffc00cf2b4397164ef5f44` |
| Create auction | `1558041e519917a0f25312498d0c99464a061ceb400a1e49a411a7f8b4e78fda` |
| Commit bidder 1 | `d3f8b21ad238f156a651a7a976d3ed8fa830cec9e3fcde6590ea08cf17100702` |
| Commit bidder 2 | `15a8ef9bffce8cbbb0fb0db532b20c78437592caa0beae6f6f844a861d23cf70` |
| Commit bidder 3 | `c704ba4e19b46afcf63e9223bb5d63ef8a64958e4e1ff2ee5f2ecd3e2698a57e` |
| Close commit phase | `e8f2a139318c81fecbc246266f9fd74debbbe6c8b73a1bf12b4174522a4b981f` |
| Settle with real proof | `87ea8cb730f3b96df3b5ddfc41b701b4ae3bbb4733f7bf0dd11adb8926be2b21` |

Negative testnet evidence:

- Replaying the accepted raw proof is rejected with `Error(Contract, #8)`.
- Submitting a 32-byte invalid proof against a closed auction is rejected with `Error(Contract, #11)`.

The rejected cases fail during Stellar RPC simulation, so they do not produce failed transaction hashes.

## Proof Statement

The prover knows private openings for the committed bids. The proof establishes that:

- each active private bid opens to its public commitment;
- the selected winner index is correct;
- the reserve price is satisfied;
- the clearing price is correct for the configured pricing mode;
- the proof is bound to the auction id, seller, token id, commitments, reserve price, pricing mode, winner index, and clearing price.

The Soroban contract does not trust user-supplied public inputs. It reconstructs the public input bytes from contract state, then verifies the raw UltraHonk proof against those reconstructed inputs.

## Privacy and Trust Boundary

Private:

- bid amounts;
- bidder salts and opening witnesses;
- losing bid values;
- local prover witness data.

Public:

- contract id and transaction hashes;
- bid commitments;
- auction id, seller hash, token id hash, reserve price, pricing mode;
- winner index, final winner address, clearing price;
- proof hash, verification-key hash, public-input hash;
- final settled state and token-flow evidence.

Trusted assumptions:

- the operator running the proof locally has access to private bid openings;
- Stellar testnet executes the Soroban contract and native token transfers;
- the Vercel deployment serves the evidence dashboard.

No oracle, credential issuer, relayer, auditor service, policy registry, association-set provider, or external compliance service is part of the current auction settlement path.

## Architecture

```mermaid
flowchart TD
  A["Seller creates auction"] --> B["Bidders commit sealed bids and escrow funds"]
  B --> C["Commit phase closes"]
  C --> D["Local prover opens private bids"]
  D --> E["Noir circuit checks commitments and settlement rules"]
  E --> F["Barretenberg generates UltraHonk proof"]
  F --> G["Soroban contract reconstructs public inputs"]
  G --> H["Contract verifies proof"]
  H --> I["Seller paid, winner gets change, losing bidders refunded"]
  I --> J["Auction state is Settled"]
```

Core components:

- `contracts/auction`: Soroban auction contract and acceptance tests.
- `circuits/auction_settle`: proof-backed sealed-bid settlement circuit.
- `circuits/procurement_lowest_bid`: private lowest-price RFQ differentiator circuit.
- `scripts`: witness generation, deployment, settlement, and negative testnet scripts.
- `web`: Next.js evidence dashboard and demo interface.
- `evidence`: current local, mutation, verifier, auditor, and testnet evidence files.

## Repository Layout

```text
zkauction/
|-- circuits/
|   |-- auction_settle/
|   |   |-- src/main.nr
|   |   |-- Prover.toml
|   |   `-- target/
|   `-- procurement_lowest_bid/
|       `-- src/main.nr
|-- contracts/
|   `-- auction/
|       |-- src/
|       `-- Cargo.toml
|-- evidence/
|   |-- auditor-receipt.json
|   |-- local-latest.json
|   |-- mutation-results.json
|   |-- public-input-manifest.json
|   |-- testnet-latest.json
|   |-- testnet-links.md
|   |-- tool-versions.txt
|   `-- verifier-artifacts.json
|-- scripts/
|   |-- build-witness.ts
|   |-- deploy_testnet_real.sh
|   |-- e2e_testnet_settle.sh
|   |-- invalid_proof_testnet.sh
|   |-- resume_settle_auction3.sh
|   `-- verify-local.ps1
|-- web/
|   |-- src/app/
|   |-- src/components/
|   `-- src/lib/
|-- docs/demo-script.md
`-- README.md
```

`TESTNET_DEPLOYMENT.md` is retained as a historical deployment log. The current source of truth for deployment evidence is `evidence/testnet-latest.json`.

## Local Setup

WSL Ubuntu is the canonical environment for Rust, Soroban, Noir, Barretenberg, and Stellar CLI.

```bash
sudo apt update
sudo apt install -y build-essential pkg-config libssl-dev curl git jq unzip
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
source "$HOME/.cargo/env"
rustup target add wasm32-unknown-unknown
curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
sudo apt install -y nodejs
npm install -g corepack
corepack enable
cargo install --locked stellar-cli
stellar network add testnet \
  --rpc-url https://soroban-testnet.stellar.org \
  --network-passphrase "Test SDF Network ; September 2015"
cd /mnt/d/dorahack/stellar/zkauction
```

Install web dependencies:

```bash
npm --prefix web install
```

## Local Verification

Contract tests:

```bash
cargo test --manifest-path contracts/auction/Cargo.toml
```

Auction settlement circuit:

```bash
cd circuits/auction_settle
nargo check
nargo test
```

Procurement RFQ circuit:

```bash
cd circuits/procurement_lowest_bid
nargo check
nargo test
```

Web build and lint:

```bash
npm --prefix web run build
npm --prefix web run lint
```

Witness builder smoke:

```bash
npm run build:witness -- scripts/witness.example.json evidence/witness-smoke.toml
```

## Testnet Deployment

Use throwaway Stellar testnet identities only. Do not use mainnet accounts, real funds, private production keys, or persistent credentials.

Deploy a real-verifier contract:

```bash
cd /mnt/d/dorahack/stellar/zkauction
SOURCE=<throwaway-source-alias> scripts/deploy_testnet_real.sh
```

Run the full auction lifecycle:

```bash
cd /mnt/d/dorahack/stellar/zkauction
SOURCE=<throwaway-source-alias> \
AUCTION_CONTRACT_ID=<real-verifier-contract-id> \
scripts/e2e_testnet_settle.sh
```

Run invalid-proof rejection:

```bash
cd /mnt/d/dorahack/stellar/zkauction
SOURCE=<throwaway-source-alias> \
AUCTION_CONTRACT_ID=<real-verifier-contract-id> \
scripts/invalid_proof_testnet.sh
```

Important verifier boundary: the contract reconstructs public inputs internally. The testnet scripts submit raw UltraHonk proof bytes as the `proof` argument.

## Web Demo

Run locally:

```bash
cd web
npm run dev
```

Build locally:

```bash
npm run build
npm run lint
```

Production demo:

```text
https://zkauction.vercel.app
```

## Evidence Files

- `evidence/testnet-latest.json`: latest real-verifier deployment, accepted flow, transaction hashes, final state, and rejected cases.
- `evidence/testnet-links.md`: Stellar Expert links for the latest deployment.
- `evidence/verifier-artifacts.json`: proof, verification-key, and public-input hashes and sizes.
- `evidence/auditor-receipt.json`: compact receipt for judges and auditors.
- `evidence/mutation-results.json`: Soroban and Noir positive and negative test inventory.
- `evidence/public-input-manifest.json`: public-input order, verifier boundary, and mutation matrix.
- `evidence/local-latest.json`: local proof and contract evidence.
- `evidence/tool-versions.txt`: tool versions used for reproducibility.

## Current Limitations

- The deployed end-to-end flow is the sealed-bid auction settlement path.
- Procurement/RFQ support is currently a tested Noir circuit differentiator, not a separate deployed procurement contract.
- Private witnesses are supplied to the local prover and are intentionally excluded from evidence files.
- Rejected replay and invalid-proof attempts fail during RPC simulation and therefore do not produce failed transaction hashes.
- The public web demo is hosted on Vercel; the contract and proof evidence are on Stellar testnet.

## Safety Notes

- No mainnet deployment is required.
- No real funds are used.
- Testnet identities are disposable.
- Private witnesses and secrets must not be committed.
- Public hosting is optional for forks; this deployment uses Vercel for the submitted demo.

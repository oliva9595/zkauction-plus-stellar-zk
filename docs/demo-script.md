# zkAuction++ Demo Video Script

## 1. The Problem
- Explain the problem with public auctions: naive on-chain sealed bids leak strategy and invite copy-trading before settlement.
- Off-chain trusted auctioneers require participants to trust them not to view bids or tamper with the settlement.
- Introduce zkAuction++: true bid privacy during the auction via commitments, and decentralized, trustless settlement on Stellar using Zero-Knowledge proofs.

## 2. Generating the Proof
- Show the local terminal or dashboard.
- Create an auction and have 3 bidders commit sealed bids with escrowed tokens on the Stellar testnet.
- Close the auction phase.
- Run the off-chain Prover which opens the private bids, verifies the reserve price/clearing price, and generates an UltraHonk proof.
- Highlight the private witness (bid values) and public inputs (commitments, winner index, clearing price).

## 3. On-Chain Verification
- Submit the generated proof to the Soroban smart contract.
- The contract reconstructs the public inputs from the on-chain auction state.
- Show the successful verification log and the Stellar transaction hash.
- Confirm the on-chain state transition: seller is paid, winner gets change, losers are refunded, and the contract escrow balance is completely drained (0).

## 4. Negative Test
- Attempt to replay the settlement transaction and watch it fail.
- Attempt to mutate the clearing price or provide a mismatched auction ID. 
- Show that the Soroban contract reverts because the mutated public inputs cause the proof verification to fail.

## 5. Auditor Receipt
- Open the Developer Evidence Dashboard.
- Show the auditor receipt: the verified contract ID, transaction hashes, the exact proof hash, the verifying-key hash, and the final state.
- Emphasize that anyone can verify the fairness of the auction after the fact without learning the losing bids.

# zkAuction++ Testnet Links

**Status:** PASS. Contract `CCSU...FXAE` uses the production UltraHonk verifier and accepted a real 14,592-byte proof.

- [Real-verifier contract](https://stellar.expert/explorer/testnet/contract/CCSUFIHBM54EHMTFCWW67UOTP2LK7AWOOUTQ6TLYI3R72MWCDVZWFXAE)
- [Deploy contract](https://stellar.expert/explorer/testnet/tx/ba4983035ba4fe10269ebf310ab27fbe7a5176f8f2ffc00cf2b4397164ef5f44)
- [Create auction](https://stellar.expert/explorer/testnet/tx/1558041e519917a0f25312498d0c99464a061ceb400a1e49a411a7f8b4e78fda)
- [Commit bid 1](https://stellar.expert/explorer/testnet/tx/d3f8b21ad238f156a651a7a976d3ed8fa830cec9e3fcde6590ea08cf17100702)
- [Commit bid 2](https://stellar.expert/explorer/testnet/tx/15a8ef9bffce8cbbb0fb0db532b20c78437592caa0beae6f6f844a861d23cf70)
- [Commit bid 3](https://stellar.expert/explorer/testnet/tx/c704ba4e19b46afcf63e9223bb5d63ef8a64958e4e1ff2ee5f2ecd3e2698a57e)
- [Close commit phase](https://stellar.expert/explorer/testnet/tx/e8f2a139318c81fecbc246266f9fd74debbbe6c8b73a1bf12b4174522a4b981f)
- [Settle with real proof](https://stellar.expert/explorer/testnet/tx/87ea8cb730f3b96df3b5ddfc41b701b4ae3bbb4733f7bf0dd11adb8926be2b21)
- [Invalid-proof auction create](https://stellar.expert/explorer/testnet/tx/bb472d519f91c73729b283cc8e39b446c217b4e11d03e64f71e94d42e36b72f1)
- [Invalid-proof auction close](https://stellar.expert/explorer/testnet/tx/c8b66f9c6d565259504e0ad99714893bf3fda180d25d8386b0498dd3eb18c2c2)

The final contract state is `Settled`, the clearing price is `70`, and the contract token balance is `0`. A replay of the accepted raw proof was rejected with contract error `#8`; a 32-byte invalid proof against a separate closed auction was rejected with contract error `#11`.

The CLI skipped WASM upload on this latest deploy because the same WASM was already installed on testnet. The previous real-verifier contract `CAAQ...5IPK` and older mock-verifier contract `CBYU...PYCH` remain historical context only and are not counted as the latest proof-backed evidence.

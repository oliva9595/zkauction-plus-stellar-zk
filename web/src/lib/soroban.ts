import { Client } from './auctionClient';

export const RPC_URL = 'https://soroban-testnet.stellar.org';
export const NETWORK_PASSPHRASE = 'Test SDF Network ; September 2015';

export const AUCTION_CONTRACT_ID = 'CCSUFIHBM54EHMTFCWW67UOTP2LK7AWOOUTQ6TLYI3R72MWCDVZWFXAE';
export const NATIVE_TOKEN_CONTRACT_ID = 'CDLZFC3SYJYDZT7K67VZ75HPJVIEUVNIXF47ZG2FB2RMQQVU2HHGCYSC';
export const VERIFIED_AUCTION_ID = BigInt(1);
export const READONLY_PUBLIC_KEY = 'GAD2RVSOPC2UQ5OFANL3QUQMISN2AQ7YFEDYR5QXFQFFD2LUYNCTC73X';

export const auctionClient = new Client({
  networkPassphrase: NETWORK_PASSPHRASE,
  contractId: AUCTION_CONTRACT_ID,
  rpcUrl: RPC_URL,
  publicKey: READONLY_PUBLIC_KEY,
});

export const getAuctionClient = (publicKey: string) =>
  new Client({
    networkPassphrase: NETWORK_PASSPHRASE,
    contractId: AUCTION_CONTRACT_ID,
    rpcUrl: RPC_URL,
    publicKey,
  });

export const TESTNET_EXPLORER_BASE = 'https://stellar.expert/explorer/testnet';

export const TESTNET_EVIDENCE = {
  deployTx: 'ba4983035ba4fe10269ebf310ab27fbe7a5176f8f2ffc00cf2b4397164ef5f44',
  createAuctionTx: '1558041e519917a0f25312498d0c99464a061ceb400a1e49a411a7f8b4e78fda',
  bidder1CommitTx: 'd3f8b21ad238f156a651a7a976d3ed8fa830cec9e3fcde6590ea08cf17100702',
  bidder2CommitTx: '15a8ef9bffce8cbbb0fb0db532b20c78437592caa0beae6f6f844a861d23cf70',
  bidder3CommitTx: 'c704ba4e19b46afcf63e9223bb5d63ef8a64958e4e1ff2ee5f2ecd3e2698a57e',
  closeTx: 'e8f2a139318c81fecbc246266f9fd74debbbe6c8b73a1bf12b4174522a4b981f',
  settleTx: '87ea8cb730f3b96df3b5ddfc41b701b4ae3bbb4733f7bf0dd11adb8926be2b21',
  invalidProofCreateTx: 'bb472d519f91c73729b283cc8e39b446c217b4e11d03e64f71e94d42e36b72f1',
  invalidProofCloseTx: 'c8b66f9c6d565259504e0ad99714893bf3fda180d25d8386b0498dd3eb18c2c2',
  proofSha256: 'c9fb7f385bf67712da6604ec37eaba71c88be4da5d69a214122f19dadae21758',
  vkSha256: 'a552b981a1b0fc1dedf7b47b0932c6f2d54fea96245ad8f5c75e0cd3515f0539',
  publicInputsSha256: '31812dfed485f8433313b646c17eab6c7f80c56e9e0872335d940702119d6aaf',
  invalidProofRejection: 'Error(Contract, #11)',
  replayRejection: 'Error(Contract, #8)',
} as const;

const { readFileSync, writeFileSync } = require("node:fs");
const { resolve } = require("node:path");

type Input = {
  bids: string[];
  blindings: string[];
  active: boolean[];
  auctionId: string;
  seller: string;
  tokenId: string;
  commitments: string[];
  reservePrice: string;
  secondPrice: boolean;
  winnerIndex?: number;
  clearingPrice?: string;
};

const FIELD_COUNT = 8;

function requireArray(name: string, values: unknown[]): void {
  if (values.length !== FIELD_COUNT) {
    throw new Error(`${name} must contain exactly ${FIELD_COUNT} values`);
  }
}

function quote(value: string): string {
  return JSON.stringify(value);
}

function buildWitness(input: Input): string {
  requireArray("bids", input.bids);
  requireArray("blindings", input.blindings);
  requireArray("active", input.active);
  requireArray("commitments", input.commitments);

  const activeBids = input.bids
    .map((value, index) => ({ value: BigInt(value), index }))
    .filter(({ index }) => input.active[index])
    .sort((left, right) => (left.value > right.value ? -1 : left.value < right.value ? 1 : 0));

  if (activeBids.length === 0) {
    throw new Error("at least one bid must be active");
  }

  const winnerIndex = input.winnerIndex ?? activeBids[0].index;
  const reserve = BigInt(input.reservePrice);
  const expectedPrice = input.secondPrice
    ? activeBids[1]?.value && activeBids[1].value > reserve
      ? activeBids[1].value
      : reserve
    : activeBids[0].value;
  const clearingPrice = BigInt(input.clearingPrice ?? expectedPrice.toString());

  if (winnerIndex !== activeBids[0].index) {
    throw new Error(`winnerIndex must be ${activeBids[0].index}`);
  }
  if (activeBids[0].value < reserve) {
    throw new Error("highest bid is below reservePrice");
  }
  if (clearingPrice !== expectedPrice) {
    throw new Error(`clearingPrice must be ${expectedPrice}`);
  }
  input.active.forEach((active, index) => {
    if (!active && BigInt(input.commitments[index]) !== 0n) {
      throw new Error(`inactive commitment ${index} must be zero`);
    }
  });

  return [
    `bids = [${input.bids.map(quote).join(", ")}]`,
    `blindings = [${input.blindings.map(quote).join(", ")}]`,
    `active = [${input.active.join(", ")}]`,
    `auction_id = ${quote(input.auctionId)}`,
    `seller = ${quote(input.seller)}`,
    `token_id = ${quote(input.tokenId)}`,
    `commitments = [${input.commitments.map(quote).join(", ")}]`,
    `reserve_price = ${quote(input.reservePrice)}`,
    `second_price = ${input.secondPrice}`,
    `winner_index = ${quote(String(winnerIndex))}`,
    `clearing_price = ${quote(clearingPrice.toString())}`,
    "",
  ].join("\n");
}

const [inputPath, outputPath = "circuits/auction_settle/Prover.toml"] = process.argv.slice(2);
if (!inputPath) {
  throw new Error("usage: node scripts/build-witness.ts <input.json> [Prover.toml]");
}

const input = JSON.parse(readFileSync(resolve(inputPath), "utf8")) as Input;
writeFileSync(resolve(outputPath), buildWitness(input), "utf8");
console.log(`Wrote ${resolve(outputPath)}`);

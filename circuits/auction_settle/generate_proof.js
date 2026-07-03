const fs = require('fs');
const { BarretenbergBackend } = require('@noir-lang/backend_barretenberg');

async function main() {
  try {
    const circuitStr = fs.readFileSync('./target/auction_settle.json', 'utf-8');
    const circuit = JSON.parse(circuitStr);
    
    const witnessGz = fs.readFileSync('./target/auction_settle.gz');
    
    console.log('Initializing backend...');
    const backend = new BarretenbergBackend(circuit, { threads: 1 });
    
    console.log('Generating Proof...');
    const proofInfo = await backend.generateProof(witnessGz);
    
    fs.mkdirSync('./target/proof_e2e', { recursive: true });
    fs.writeFileSync('./target/proof_e2e/proof', Buffer.from(proofInfo.proof));
    console.log('Proof written to ./target/proof_e2e/proof');
    process.exit(0);
  } catch (err) {
    console.error('Error:', err);
    process.exit(1);
  }
}
main();

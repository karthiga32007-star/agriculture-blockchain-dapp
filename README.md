# Agriculture DApp (Sepolia)

Farmers list produce, buyers pay into escrow, farmer ships, buyer confirms
delivery and the funds are released to the farmer.

## Setup
1. `npm install`
2. Copy `.env.example` to `.env` and fill in your Sepolia RPC URL (Infura/Alchemy)
   and the private key of a **test** wallet holding Sepolia ETH.
3. `npx hardhat compile`
4. `npm run deploy:sepolia`  (writes the contract address into `frontend/config.js`)
5. `npm run serve` and open http://localhost:3000
6. Click **Connect MetaMask** (it will switch you to Sepolia).

## Flow
1. Farmer: List produce
2. Buyer: Buy (exact price is held in the contract)
3. Farmer: Mark shipped
4. Buyer: Confirm delivery -> funds go to the farmer
(Farmer can cancel a listing only while it is still "Listed".)

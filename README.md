# CSC15010 Blockchain and Applications - Lab 03

SpeedRun Ethereum challenges implemented with Scaffold-ETH 2 (Hardhat + Solidity):
Tokenization, Crowdfunding, Token Vendor, Dice Game, DEX, and Oracles.

## Challenges

| # | Folder | Contract(s) | What it does |
|---|--------|-------------|--------------|
| 0 | `challenge-tokenization` | `YourCollectible.sol` | ERC-721 collectible with `mintItem(to, uri)`, enumerable ownership, and token URI storage |
| 1 | `challenge-crowdfunding` | `CrowdFund.sol` | Threshold crowdfunding: contribute, execute after deadline, refund when under threshold, `receive()` routes into `contribute()` |
| 2 | `challenge-token-vendor` | `YourToken.sol`, `Vendor.sol` | 1000 GLD ERC-20 supply and a vendor buying at 100 tokens/ETH and selling back at the inverse price |
| 3 | `challenge-dice-game` | `RiggedRoll.sol` | Predicts `DiceGame`'s blockhash/nonce roll and only calls `rollTheDice()` on winning rolls |
| 4 | `challenge-dex` | `DEX.sol` | Constant-product AMM with 0.3% fee, ETH/BAL swaps, and LP deposit/withdraw |
| 6 | `challenge-oracles` | `WhitelistOracle.sol`, `StakingOracle.sol`, `OptimisticOracle.sol` | Oracle designs with an implemented optimistic assertion/proposal/dispute/claim flow |

The short report is in `report/` (`main.typ`, compiled `main.pdf`).

## Running the tests

Each challenge uses the official Hardhat test suites from `se-2-challenges`:

```bash
cd challenge-<name>
node .yarn/releases/yarn-4.18.1.cjs workspace @se-2/hardhat test
```

Verified local results:

| Challenge | Passing tests |
|-----------|---------------|
| tokenization | 3 |
| crowdfunding | 13 |
| token-vendor | 13 |
| dice-game | 8 |
| dex | 12 |
| oracles (OptimisticOracle) | 35 |

## Sepolia deployments

- Tokenization: `YourCollectible` `0x73f461b2f311111b29226f98fed48047e2f9a7ed`
- Crowdfunding: `CrowdFund` `0x209f58d2a87c444fa6074e15ba6eb49d64c2e8d1`
- Token Vendor: `Vendor` `0x89b84dfa09c6d07437f9f3f6f32d345ad1e25dc7`
- Dice Game: `RiggedRoll` `0xd86e913865601e94b8cd82ffd2347d9152a271c4`
- DEX: `DEX` `0x6775cbbca5a27d656fbcaecef74096950062a547`
- Oracles: `OptimisticOracle` `0x6207fb5d3f75b4c667b2b2d4b4a7b5cd5b137f3e`

Deployer: `0x99677809c566e09b383baf03384a922bc69e49da`

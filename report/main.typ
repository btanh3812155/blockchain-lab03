#import "report.typ": report

#set page("a4",
   numbering: "1"
)
#set text(size: 14pt, lang: "vi")
#set par(first-line-indent: (
   amount: 1em,
   all: true
))
#set heading(numbering: "1.a.")

// vertical spacing for table of contents
#show outline.entry.where(
   level: 1
): set block(above: 1.5em)

// page break on h1
#show heading.where(level: 1): el => [
   #pagebreak(weak: true)
   #el
]

#report(
   title: [Báo cáo Lab 03],
   subtitle: [Blockchain and Applications
   
   Lab 03: SpeedRun Ethereum],
   authors: (
      ("23127021", "Bùi Thế Anh"),
   ),
)

#outline()

= Submission

- Repo: https://github.com/btanh3812155/blockchain-lab03
- Profile: https://github.com/btanh3812155
- Deployer: `0x99677809c566e09b383baf03384a922bc69e49da`
- Contracts:
  - Tokenization (`YourCollectible`): `0x73f461b2f311111b29226f98fed48047e2f9a7ed`
  - Crowdfunding (`CrowdFund`): `0x209f58d2a87c444fa6074e15ba6eb49d64c2e8d1`
  - Token Vendor (`Vendor`): `0x89b84dfa09c6d07437f9f3f6f32d345ad1e25dc7`
  - Dice Game (`RiggedRoll`): `0xd86e913865601e94b8cd82ffd2347d9152a271c4`
  - DEX (`DEX`): `0x6775cbbca5a27d656fbcaecef74096950062a547`
  - Oracles (`OptimisticOracle`): `0x6207fb5d3f75b4c667b2b2d4b4a7b5cd5b137f3e`
- Proof: Sepolia Etherscan verified contracts (links above) and SpeedRun Ethereum profile: https://speedrunethereum.com/builders?address=0x99677809c566e09b383baf03384a922bc69e49da


= Challenge Answers
== Tokenization

- *Can you mint with no funds?* No. `mintItem` writes to storage and must pay gas, so a wallet with 0 ETH fails with insufficient funds; view calls are free.

== Crowdfunding

- *What happens if you withdraw again after already withdrawing?* With `openToWithdraw` true, the first call zeroes `balances[msg.sender]` before sending ETH; a second call still succeeds but sends 0 wei while spending gas, unless the caller rejects zero-value transfers. `balances` is keyed per address, so other users are unaffected.
- *Why did `timeLeft()` stay frozen locally?* Default Hardhat/anvil automine advances `block.timestamp` only when a new block is produced (a transaction or `evm_mine`); use `evm_increaseTime` plus `evm_mine`, or a block-time node, to see it change.
- *Can you withdraw freely after the deadline?* Only after `execute()` finds `address(this).balance < threshold` and sets `openToWithdraw = true`. Before that `withdraw()` reverts `NotOpenToWithdraw`, and after successful completion `notCompleted` blocks it.

== Token Vendor

- *Why `approve()` before selling?* `YourToken` balances live inside the token contract, so Vendor cannot move them directly. The user grants Vendor an allowance via `approve()`, then `sellTokens()` calls `transferFrom(msg.sender, address(this), amount)` and returns ETH.
- *Should owner `withdraw()` exist in production, and would removing it attract more users?* No: it lets the owner drain the ETH backing buybacks (rug-pull risk), so immutable reserves make the token safer to trust. The lab keeps it only because Checkpoint 3 tests expect it.

== Dice Game

- *Is the roll predictable?* Yes. `rollTheDice()` computes `keccak256(abi.encodePacked(blockhash(block.number - 1), address(this), nonce)) % 16`; all inputs are public, so a contract can reproduce the roll in the same block.
- *Why use a contract instead of Node.js?* Atomicity: `RiggedRoll.riggedRoll()` checks the roll and calls `rollTheDice()` in one transaction, reverting `NotWinningRoll` when roll > 5. An off-chain script can lose the 0.002 ETH fee if another transaction changes the nonce or lands in the next block.
- *Who can call `withdraw()` on `RiggedRoll`?* Only the owner (`onlyOwner`), set to the frontend/burner wallet at deployment. It can send prizes to any target address; other callers revert with `OwnableUnauthorizedAccount`.

== Build a DEX

- `price()` applies the 0.3% fee via `997/1000`: `yOutput = xInput * 997 * yReserves / (1000 * xReserves + xInput * 997)`; `price(1 ETH, 5 ETH, 5 BAL) = 831248957812239453` base units (≈ 0.8312 BAL).
- `init()` is single-use (`DexAlreadyInitialized`); `ethToToken()` uses `address(this).balance - msg.value` as the pre-swap reserve; `deposit()` adds `1 wei` to `tokenDeposit` to round up and mints `msg.value * totalLiquidity / ethReserve` LP.
- `withdraw()` burns LP and returns both assets proportionally; swaps lack `minAmountOut`/`deadline`, so they are sandwichable until a slippage tolerance is added.
- 12 tests passing; Sepolia pool initialized with 0.02 ETH + 0.02 BAL via `DEX_INIT_ETH`; `EthToTokenSwap` emits `(swapper, tokenOutput, ethInput)`.

== Oracles

- `WhitelistOracle`: median of feeds with timestamps within `STALE_DATA_WINDOW = 24` seconds; swap-and-pop `removeOracle()`; owner key compromise or >50% provider collusion breaks it.
- `StakingOracle`: `MINIMUM_STAKE = 100 ORA`, `BUCKET_WINDOW = 24` blocks, `MAX_DEVIATION_BPS = 1000` (10%), `MISREPORT_PENALTY = 100 ORA`, `INACTIVITY_PENALTY = 1 ORA` per missed bucket, `WAITING_PERIOD = 2` buckets; rewards and stake are in ORA.
- `OptimisticOracle`: `bond = 2 * reward`, `MINIMUM_ASSERTION_WINDOW = 180 s`, `DISPUTE_WINDOW = 180 s`; disputed winner gets `reward + bond`, loser's bond goes to `decider`, undisputed proposer gets `reward + bond`, expired/no-proposal refund returns `reward`; `getResolution()` reverts `NotProposedAssertion` on expired assertions.
- 35 OptimisticOracle tests passing; `OptimisticOracle` and `Decider` verified on Sepolia.

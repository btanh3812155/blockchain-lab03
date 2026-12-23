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

- *Ownership?* The address returned by `ownerOf(tokenId)`; only the owner or an approved operator can transfer it, emitting `Transfer`.
- *Approvals?* `approve` authorizes one token, `setApprovalForAll` an operator; `balanceOf` counts holdings.
- *Mint?* `mintItem` is public in the lab; a wallet still needs ETH for gas.

== Crowdfunding

- *Withdraw twice?* The first call zeroes the balance; the second sends 0 ETH and succeeds.
- *Execute twice?* Before funding it only sets `openToWithdraw` (harmless); after completion `notCompleted` blocks it.
- *Deadline?* `execute()` sends the full balance to `FundingRecipient` if `balance >= threshold`, otherwise opens refunds; `receive()` routes direct ETH into `contribute()`.

== Token Vendor

- *Buy 10 for 0.1 ETH?* Yes: `tokensPerEth = 100`, provided the Vendor holds enough GLD.
- *Why approve?* `sellTokens` uses `transferFrom`, so the Vendor needs an allowance; approve only the needed amount.
- *Withdraw?* `withdraw()` is `onlyOwner` and can drain all ETH, which would break buybacks.

== Dice Game

- *Predictable roll?* Yes: `keccak256(blockhash(block.number - 1), DiceGame, nonce) % 16` is fully public and deterministic.
- *RiggedRoll?* It recomputes the roll, reverts `NotWinningRoll` for rolls above 5, and only calls `rollTheDice{value: 0.002 ether}()` when winning.
- *Prize?* It goes to `RiggedRoll`; `withdraw` is `onlyOwner` and checks `InsufficientBalance`.

== DEX

- *Fee?* `xInputWithFee = xInput * 997`; `yOutput = xInputWithFee * yReserves / (1000 * xReserves + xInputWithFee)`; the fee stays in the pool.
- *Reserves?* Subtract `msg.value` from the ETH balance before quoting; `deposit()` adds 1 wei to the token amount so integer rounding does not underfund the pool; `init()` runs once.
- *Slippage?* Swaps lack `minOut` and `deadline`, so sandwich attacks are possible; add both checks.

== Oracles

- *Whitelist risks?* Owner-key compromise, collusion, or a compromised `SimpleOracle` can skew the median.
- *Staking?* Manipulation needs a majority of effective stake, and deviation above 10% risks slashing.
- *Optimistic?* Outcomes are accepted unless disputed; proposer and disputer post `2x` bonds, the decider settles, the loser's bond goes to the decider, and the winner gets reward + bond.

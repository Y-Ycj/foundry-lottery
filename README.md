# Foundry Smart Contract Lottery (Raffle)

A decentralized lottery (raffle) smart contract built with **Solidity** and **Foundry**, integrated with **Chainlink VRF** for provable randomness and **Chainlink Automation** for automated winner selection.

This project is based on a classic raffle workflow:

1. Users enter the raffle by paying an entrance fee
2. The contract keeps track of all players
3. Chainlink Automation checks whether upkeep is needed
4. When conditions are met, the contract requests a random number from Chainlink VRF
5. A winner is selected fairly and automatically receives the prize pool

---

## Features

- Decentralized raffle entry
- Automatic winner selection
- Provably random winner generation via Chainlink VRF
- Automated upkeep execution via Chainlink Automation
- Unit tests and integration tests with Foundry
- Local development and testnet deployment support

---

## Tech Stack

- **Solidity**
- **Foundry**
- **Chainlink VRF**
- **Chainlink Automation**
- **Sepolia** testnet

---

## How It Works

### 1. Enter the raffle
Users call `enterRaffle()` and send enough ETH to join the game.

### 2. Check upkeep
The `checkUpkeep()` function verifies whether the raffle should move to winner selection.

Typical conditions include:

- enough time has passed
- raffle state is open
- there is at least one player
- the contract has ETH balance

### 3. Perform upkeep
If upkeep is needed, `performUpkeep()` is called.

This function:

- changes the raffle state
- requests randomness from Chainlink VRF

### 4. Fulfill randomness
Chainlink VRF Coordinator calls `fulfillRandomWords()` asynchronously.

This function:

- uses the random value to choose a winner
- resets the raffle
- transfers the contract balance to the winner

---

## Project Structure

```bash
.
├── src/                # Smart contracts
├── script/             # Deployment and interaction scripts
├── test/               # Unit and integration tests
├── lib/                # Dependencies
├── foundry.toml        # Foundry configuration
└── README.md
```

---

## Getting Started

### Prerequisites

Make sure you have installed:

- [Foundry](https://book.getfoundry.sh/getting-started/installation)
- Git

Initialize Foundry tools if needed:

```bash
foundryup
```

---

## Installation

Clone the repository:

```bash
git clone https://github.com/YOUR_GITHUB_USERNAME/YOUR_REPOSITORY_NAME.git
cd YOUR_REPOSITORY_NAME
```

Install dependencies:

```bash
forge install smartcontractkit/chainlink-brownie-contracts@0.6.1
```

Build the project:

```bash
forge build
```

---

## Running Tests

Run all tests:

```bash
forge test
```

Run tests with more logs:

```bash
forge test -vv
```

Run a specific test file:

```bash
forge test --match-path test/unit/RaffleTest.t.sol
```

Run a specific test function:

```bash
forge test --match-test testPerformUpkeepUpdatesRaffleStateAndEmitsRequestId
```

---

## Deployment

### Local Anvil deployment

Start a local node:

```bash
make anvil
```

Deploy in another terminal:

```bash
forge script script/DeployRaffle.s.sol:DeployRaffle --rpc-url http://127.0.0.1:8545 --private-key YOUR_PRIVATE_KEY --broadcast
```

### Sepolia deployment

Before deployment, create a `.env` file and configure environment variables such as:

```bash
SEPOLIA_RPC_URL=your_rpc_url
PRIVATE_KEY=your_private_key
ETHERSCAN_API_KEY=your_api_key
```

Then run:

```bash
forge script script/DeployRaffle.s.sol:DeployRaffle --rpc-url $SEPOLIA_RPC_URL --broadcast --verify -vvvv
```

> Do not upload your `.env` file or private key to GitHub.

---

## Key Concepts Practiced

This project is especially useful for learning:

- smart contract state management
- payable functions
- arrays and player tracking
- custom errors and events
- Chainlink VRF request/fulfillment flow
- Chainlink Automation `checkUpkeep` / `performUpkeep` separation
- asynchronous callback design
- Solidity unit and integration testing with Foundry

---

## Example Raffle Flow

1. Player A enters
2. Player B enters
3. Player C enters
4. Time interval passes
5. `checkUpkeep()` returns true
6. `performUpkeep()` requests random words
7. VRF Coordinator calls `fulfillRandomWords()`
8. Winner is selected
9. Prize is transferred
10. Raffle resets for the next round

---

## Security Notes

- Never commit `.env`
- Never expose private keys
- Always verify your network configuration before broadcasting transactions
- Test locally before deploying to a live testnet

A recommended `.gitignore` includes:

```gitignore
.env
broadcast/
cache/
out/
```

---

## Learning Goals

This project helped me understand:

- how off-chain services interact with smart contracts
- why randomness cannot be safely generated on-chain by naive methods
- why Automation and VRF are separated into different responsibilities
- how to write better tests for asynchronous contract workflows

---
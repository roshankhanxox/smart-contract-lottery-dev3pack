# 🎰 Chainlink Raffle - Provably Fair Lottery

A decentralized, provably fair lottery system built with Solidity and Foundry, leveraging Chainlink VRF v2.5 for verifiable randomness and Chainlink Automation for trustless execution.

## 📋 Table of Contents

- [Features](#-features)
- [Architecture](#-architecture)
- [Prerequisites](#-prerequisites)
- [Installation](#-installation)
- [Configuration](#-configuration)
- [Deployment](#-deployment)
- [Testing](#-testing)
- [Usage](#-usage)
- [How It Works](#-how-it-works)
- [Chainlink Resources](#-chainlink-resources)
- [Troubleshooting](#-troubleshooting)
- [Security Considerations](#-security-considerations)

## ✨ Features

- **Provably Fair Randomness**: Uses Chainlink VRF v2.5 for cryptographically verifiable random winner selection
- **Automated Execution**: Chainlink Automation triggers lottery draws automatically
- **Gas Optimized**: Custom errors, immutable variables, and efficient storage patterns
- **Multi-Network Support**: Deploy to local Anvil testnet or Sepolia testnet
- **Comprehensive Testing**: Unit and integration tests with Foundry

## 🏗️ Architecture

### Chainlink VRF Flow

The lottery uses a two-step process for random winner selection to ensure fairness and verifiability:

![Chainlink VRF Flow](./randomwords.png)

**Key Points:**
- **Two-step process**: Request randomness, then fulfill with verified random number
- **State locked during calculation**: Prevents new entries while picking winner
- **Cryptographically verifiable**: Random number comes with proof of generation
- **Manipulation-proof**: Cannot predict or manipulate the outcome

### Chainlink Automation Flow

Chainlink Automation acts as a decentralized cron job to trigger lottery draws:

![Chainlink Automation Flow](./chainlinkkeepers.png)

**Key Points:**
- **Automation is a decentralized cron job**: No centralized server needed
- **Checks every block**: Continuously monitors if work needs to be done
- **Conditional execution**: Only acts when all conditions are met
- **Fully automated**: No manual intervention required

## 📦 Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation) installed
- [Git](https://git-scm.com/downloads)
- Sepolia ETH for testnet deployment ([Sepolia Faucet](https://sepoliafaucet.com/))
- Testnet LINK tokens ([Chainlink Faucet](https://faucets.chain.link/sepolia))
- RPC provider (Alchemy, Infura, or similar)

## 🚀 Installation

1. **Clone the repository**

```bash
git clone <your-repo-url>
cd live
```

2. **Install dependencies**

```bash
forge install
```

3. **Install Chainlink contracts** (if not already included)

```bash
forge install smartcontractkit/chainlink-brownie-contracts --no-commit
```

4. **Build the project**

```bash
forge build
```

## ⚙️ Configuration

### 1. Environment Setup

Create a `.env` file in the root directory:

```bash
cp .env.example .env
```

Edit `.env` with your credentials:

```bash
PRIVATE_KEY=your_private_key_here
SEPOLIA_RPC_URL=https://eth-sepolia.g.alchemy.com/v2/YOUR_API_KEY
ETHERSCAN_API_KEY=your_etherscan_api_key
RAFFLE_ADDRESS=deployed_contract_address_after_deployment
```

Load environment variables:

```bash
source .env
```

### 2. Chainlink VRF Subscription Setup

1. Visit [Chainlink VRF Subscription Manager](https://vrf.chain.link/sepolia)
2. Connect your wallet
3. Click **"Create Subscription"**
4. Fund your subscription with testnet LINK (minimum 2 LINK recommended)
5. Copy your **Subscription ID**
6. Update `script/HelperConfig.s.sol`:

```solidity
function getSepoliaConfig() public pure returns (NetworkConfig memory) {
    return NetworkConfig({
        entranceFee: 0.001 ether,
        interval: 45, // 45 seconds between draws
        vrfCoordinator: 0x9DdfaCa8183c41ad55329BdeeD9F6A8d53168B1B,
        gasLane: 0x787d74caea10b2b357790d5b5247c2f63d1d91572a9846f780606e4d953677ae,
        subscriptionId: YOUR_SUBSCRIPTION_ID, // UPDATE THIS
        callbackGasLimit: 100000
    });
}
```

## 🚢 Deployment

### Local Deployment (Anvil)

1. **Start local node**

```bash
anvil
```

2. **Deploy in a new terminal**

```bash
forge script script/DeployRaffle.s.sol:DeployRaffle --rpc-url http://localhost:8545 --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 --broadcast
```

### Sepolia Testnet Deployment

1. **Deploy and verify**

```bash
forge script script/DeployRaffle.s.sol:DeployRaffle \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY \
  --broadcast \
  --verify \
  --etherscan-api-key $ETHERSCAN_API_KEY -vvvv
```

2. **Save the deployed contract address** to `.env`:

```bash
RAFFLE_ADDRESS=0xYourDeployedContractAddress
```

3. **Add contract as VRF Consumer**

   - Return to [VRF Subscription Manager](https://vrf.chain.link/sepolia)
   - Select your subscription
   - Click **"Add Consumer"**
   - Enter your deployed Raffle contract address
   - Confirm the transaction

4. **Register Chainlink Automation**

   - Visit [Chainlink Automation](https://automation.chain.link/sepolia)
   - Click **"Register New Upkeep"**
   - Select **"Custom logic"**
   - Enter your Raffle contract address
   - Set upkeep name (e.g., "Raffle Automation")
   - Set gas limit: `500000`
   - Fund with LINK (minimum 5 LINK recommended)
   - Complete registration

## 🧪 Testing

### Run all tests

```bash
forge test
```

### Run with verbosity

```bash
forge test -vvvv
```

### Run specific test file

```bash
forge test --match-path test/RaffleTest.t.sol
```

### Coverage report

```bash
forge coverage
```

### Gas snapshot

```bash
forge snapshot
```

## 📖 Usage

### Enter the Raffle

```bash
cast send $RAFFLE_ADDRESS "enterRaffle()" \
  --value 0.001ether \
  --private-key $PRIVATE_KEY \
  --rpc-url $SEPOLIA_RPC_URL
```

### Check Raffle Status

**Check if upkeep is needed:**

```bash
cast call $RAFFLE_ADDRESS "checkUpkeep(bytes)" "0x" --rpc-url $SEPOLIA_RPC_URL
```

**Check contract balance:**

```bash
cast balance $RAFFLE_ADDRESS --rpc-url $SEPOLIA_RPC_URL
```

**Check number of players:**

```bash
cast call $RAFFLE_ADDRESS "getNumberOfPlayers()" --rpc-url $SEPOLIA_RPC_URL
```

**Check recent winner:**

```bash
cast call $RAFFLE_ADDRESS "getRecentWinner()" --rpc-url $SEPOLIA_RPC_URL
```

**Check raffle state:**

```bash
cast call $RAFFLE_ADDRESS "getRaffleState()" --rpc-url $SEPOLIA_RPC_URL
# 0 = OPEN, 1 = CALCULATING
```

### Manual Trigger (for testing)

```bash
cast send $RAFFLE_ADDRESS "performUpkeep(bytes)" "0x" \
  --private-key $PRIVATE_KEY \
  --rpc-url $SEPOLIA_RPC_URL
```

## 🔍 How It Works

### Entry Process

1. Player calls `enterRaffle()` with entrance fee (0.001 ETH)
2. Contract validates:
   - Sufficient ETH sent
   - Raffle is in OPEN state
3. Player added to `s_players` array
4. `EnteredRaffle` event emitted

### Automated Draw Process

1. **Chainlink Automation** calls `checkUpkeep()` every block
2. **Conditions checked**:
   - Time interval passed (45 seconds by default)
   - Raffle state is OPEN
   - Contract has ETH balance
   - At least one player entered
3. If all conditions met, Automation calls `performUpkeep()`
4. **performUpkeep() execution**:
   - Validates conditions again
   - Sets state to CALCULATING (locks raffle)
   - Requests random number from Chainlink VRF
5. **VRF fulfillment**:
   - Chainlink node generates verifiable random number
   - Calls `fulfillRandomWords()` with random value
   - Winner selected: `randomWords[0] % players.length`
   - ETH transferred to winner
   - State reset to OPEN
   - `PickedWinner` event emitted

### Key Design Decisions

#### Why Array Instead of Mapping for Players?

**Choice**: Array (`address payable[]`)

**Reason**: Need random index selection
- Cannot iterate over mappings in Solidity
- Winner selection requires: `players[randomNumber % players.length]`
- Arrays allow direct index access

**Trade-off**: Higher gas cost with many players, but necessary for randomness

#### Custom Errors vs Require Strings

**Choice**: Custom errors

**Benefits**:
- More gas efficient
- Better error data (e.g., `Raffle__UpKeepNotNeeded` includes balance, player count, state)
- Cleaner code

#### RaffleState Enum

**Choice**: `enum RaffleState { OPEN, CALCULATING }`

**Purpose**: Prevent entries during winner selection

**Why**: VRF callback is asynchronous; state lock ensures consistency

#### Immutable Variables

**Choice**: Variables like `i_entranceFee`, `i_interval`

**Benefits**:
- Set once in constructor
- Gas savings on every read
- Makes deployment parameters explicit

**Trade-off**: Cannot update after deployment

#### .call{value}() vs .transfer()

**Choice**: `.call{value: amount}("")`

**Reason**:
- `.transfer()` limited to 2300 gas
- Can fail with smart contract wallets
- `.call()` forwards all gas

**Safety**: Always check success boolean

## 🔗 Chainlink Resources

### Official Documentation

- [Chainlink VRF Documentation](https://docs.chain.link/vrf)
- [Chainlink Automation Documentation](https://docs.chain.link/chainlink-automation)
- [VRF Best Practices](https://docs.chain.link/vrf/v2/best-practices)
- [Automation Best Practices](https://docs.chain.link/chainlink-automation/guides/best-practices)

### Management UIs

- [VRF Subscription Manager](https://vrf.chain.link/) - Create and manage VRF subscriptions
- [Automation Manager](https://automation.chain.link/) - Register and manage upkeeps

### Faucets

- [Sepolia ETH Faucet](https://sepoliafaucet.com/)
- [Chainlink Sepolia LINK Faucet](https://faucets.chain.link/sepolia)

### Developer Resources

- [Foundry Book](https://book.getfoundry.sh/)
- [Chainlink GitHub](https://github.com/smartcontractkit/chainlink)
- [Chainlink Brownie Contracts](https://github.com/smartcontractkit/chainlink-brownie-contracts)

## 🔧 Troubleshooting

### "InvalidRequestConfirmations" Error

**Problem**: `REQUEST_CONFIRMATIONS` too low for the network

**Solution**: Must be ≥3 for Sepolia (change in `Raffle.sol`)

```solidity
uint16 private constant REQUEST_CONFIRMATIONS = 3;
```

### "InvalidConsumer" Error

**Problem**: Contract not added to VRF subscription

**Solution**:
1. Visit [VRF Subscription Manager](https://vrf.chain.link/sepolia)
2. Select your subscription
3. Click "Add Consumer"
4. Enter deployed contract address

### "Raffle__UpKeepNotNeeded" Error

**Problem**: Automation conditions not met

**Checklist**:
- ✅ Has at least one player entered?
- ✅ Has 45 seconds passed since last draw?
- ✅ Is raffle state OPEN (not CALCULATING)?
- ✅ Does contract have ETH balance?

### VRF Not Fulfilling

**Problem**: Subscription out of LINK tokens

**Solution**:
1. Visit [VRF Subscription Manager](https://vrf.chain.link/sepolia)
2. Select your subscription
3. Click "Add funds"
4. Add testnet LINK

### Automation Not Triggering

**Problem**: Function signature mismatch or upkeep not funded

**Solutions**:
- Verify function is exactly `checkUpkeep(bytes)` (lowercase 'u')
- Ensure upkeep has sufficient LINK balance
- Check upkeep is "Active" in Automation UI

### Gas Issues

**Problem**: `callbackGasLimit` too low

**Solution**: Increase in `HelperConfig.s.sol`:

```solidity
callbackGasLimit: 500000 // Increased from 100000
```

## 🔐 Security Considerations

### Addressed Security Concerns

✅ **Randomness**: Using Chainlink VRF (not `block.timestamp` or `blockhash`)

✅ **Reentrancy**: State updated before external calls

✅ **Integer Overflow**: Solidity ^0.8.0 has built-in checks

✅ **Access Control**: Only VRF Coordinator can call `fulfillRandomWords()`

✅ **Failed Transfers**: Using `.call()` with success check

### Before Mainnet Deployment

- [ ] Complete security audit
- [ ] Add timelock for admin functions
- [ ] Implement emergency pause mechanism
- [ ] Add winner claim pattern (instead of push payment)
- [ ] Consider using Pull Payment pattern
- [ ] Set appropriate gas limits for production
- [ ] Test with various player counts
- [ ] Add comprehensive event logging

## 📝 Contract Specifications

| Parameter | Value | Description |
|-----------|-------|-------------|
| Entrance Fee | 0.001 ETH | Minimum to enter raffle |
| Interval | 45 seconds | Time between draws |
| Request Confirmations | 3 blocks | VRF security confirmations |
| Callback Gas Limit | 100,000 | Gas for VRF callback |
| Gas Lane | 0x787d... | Max gas price for VRF |

## 🛣️ Roadmap

- [ ] Add comprehensive test suite
- [ ] Gas optimization analysis
- [ ] Frontend interface (React/Next.js)
- [ ] Multiple winners support
- [ ] NFT ticket system
- [ ] Referral mechanism
- [ ] Multi-network deployment
- [ ] Security audit

## 📄 License

This project is licensed under the MIT License.

## 🤝 Contributing

Contributions are welcome! Please open an issue or submit a pull request.

## 📧 Contact

For questions or support, please open an issue on GitHub.

---

Built with ❤️ using [Foundry](https://getfoundry.sh/) and [Chainlink](https://chain.link/)

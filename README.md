# Solidity Hybrid Starter (Hardhat + Foundry)

A clean, reusable **Hardhat + Foundry hybrid template** that you can copy and use for any Solidity smart contract project.

Both tools share the exact same `src/` contracts and can live in the same `test/` and `script/` folders without interfering with each other:
- **Hardhat** compiles `./src`, runs `*.test.js` tests, and executes JS deployment/upgrade scripts.
- **Foundry** compiles `./src`, runs `*.t.sol` Solidity + fuzz tests, and executes `.s.sol` deployment scripts.

---

## 1. Folder Structure & Why Every File Exists

```text
.
├── src/
│   └── TestContract.sol           # Smart contracts deployed to the blockchain
├── test/
│   ├── TestContract.test.js       # Hardhat tests (JavaScript + Mocha/Chai + Ethers)
│   └── TestContract.t.sol         # Foundry tests (Solidity + forge-std + Fuzzing)
├── script/
│   ├── deploy.js                  # Hardhat deployment script (JS)
│   └── Deploy.s.sol               # Foundry deployment script (Solidity)
├── hardhat.config.js          # Hardhat settings (Solidity 0.8.24, paths, networks)
├── foundry.toml               # Foundry settings (Solidity 0.8.24, separate forge-cache/)
├── remappings.txt             # Maps npm packages (e.g. OpenZeppelin) for Foundry
├── package.json               # Node dependencies & npm helper scripts
├── .env.example               # Template for RPC URL, Private Key, Explorer API key
├── .gitignore                 # Prevents committing secrets (.env) & build folders
└── README.md                  # This guide
```

### Why Each File Is Used

| File / Folder | Purpose & Why It Is Needed |
| :--- | :--- |
| **`src/`** | Contains your production Solidity contracts. Both `hardhat.config.js` (`paths.sources`) and `foundry.toml` (`src`) point here so you never duplicate contract code. |
| **`test/*.test.js`** | Hardhat runs JavaScript/TypeScript tests using `ethers` and `chai`. Great for testing frontend-style flows, events, and JS scripts. Hardhat ignores `*.t.sol`. |
| **`test/*.t.sol`** | Foundry runs Solidity unit & fuzz tests (`testFuzz*`). Great for ultra-fast execution, cheatcodes (`vm.prank`, `vm.warp`, `vm.expectRevert`), and edge-case fuzzing. Foundry ignores `*.js`. |
| **`script/deploy.js`** | Used by Hardhat (`npx hardhat run`) to deploy contracts to local, testnet, or mainnet networks. |
| **`script/Deploy.s.sol`** | Used by Foundry (`forge script`) for deterministic Solidity-based deployments. |
| **`hardhat.config.js`** | Configures Solidity `0.8.24`, optimizer (`runs: 200`), custom paths (`./src`, `./test`), `hardhat`/`localhost`/`bscTestnet` (`97`)/`bsc` (`56`) networks, and BscScan verification. |
| **`foundry.toml`** | Configures Foundry with the matching Solidity `0.8.24` + optimizer settings, `libs = ["lib", "node_modules"]`, `bsc_testnet`/`bsc_mainnet` RPCs, and `cache_path = "forge-cache"`. |
| **`remappings.txt`** | Lets Foundry resolve imports from `node_modules/` (e.g. `@openzeppelin/contracts/=node_modules/@openzeppelin/contracts/`) so you only install packages once via `npm`. |
| **`package.json`** | Tracks Node devDependencies (`hardhat`, `@nomicfoundation/hardhat-toolbox`, `dotenv`) and exposes short `npm run ...` commands. |
| **`.env.example`** | Documents required environment variables (`PRIVATE_KEY`, `BSC_TESTNET_RPC_URL`, `BSC_MAINNET_RPC_URL`, `ETHERSCAN_API_KEY`). Copy it to `.env` for real deployments. |
| **`.gitignore`** | Protects `.env` (private keys!) and keeps generated folders (`node_modules/`, `lib/`, `artifacts/`, `out/`, `cache/`, `forge-cache/`) out of Git. |

---

## 2. How to Run — Hardhat (Node.js)

**Prerequisite:** Node.js (v18+ / v22 LTS).

### Step 1: Install dependencies
```bash
npm install
```

### Step 2: Compile contracts
```bash
npm run compile
# or: npx hardhat compile
```
This compiles `src/` into `artifacts/` and `cache/`.

### Step 3: Run Hardhat tests
```bash
npm test
# or: npx hardhat test
```
Runs all `test/*.test.js` files on Hardhat's built-in local EVM.

### Step 4: Run a local blockchain & deploy locally
Open **Terminal 1** (starts a local test node with funded test accounts):
```bash
npm run node
# or: npx hardhat node
```

Open **Terminal 2** (deploys `src/TestContract.sol` to that local node):
```bash
npm run deploy:local
# or: npx hardhat run script/deploy.js --network localhost
```

### Step 5: Deploy & Verify on BSC Testnet / BSC Mainnet
1. Copy `.env.example` to `.env`:
   ```bash
   cp .env.example .env
   ```
2. Fill in `PRIVATE_KEY` (and `ETHERSCAN_API_KEY` from [etherscan.io](https://etherscan.io) for BscScan v2 verification) inside `.env`. Default public BSC RPCs are already pre-filled.
3. Deploy & Verify on **BSC Testnet (Chain ID 97)**:
   ```bash
   npm run deploy:bsc-testnet
   npm run verify:bsc-testnet -- <DEPLOYED_CONTRACT_ADDRESS>
   ```
4. Deploy & Verify on **BSC Mainnet (Chain ID 56)**:
   ```bash
   npm run deploy:bsc
   npm run verify:bsc -- <DEPLOYED_CONTRACT_ADDRESS>
   ```
   *(If your contract has constructor arguments, append them after `<DEPLOYED_CONTRACT_ADDRESS>`.)*

---

## 3. How to Run — Foundry (Optional / Hybrid)

**Prerequisite:** Install Foundry (`curl -L https://foundry.paradigm.xyz | bash` then `foundryup`, or via Windows/WSL).

### Step 1: Install `forge-std` (once per project)
```bash
forge install foundry-rs/forge-std --no-git
```

### Step 2: Compile & Run Solidity + Fuzz Tests
```bash
forge build
forge test -vvv
```
*(Or via npm: `npm run test:forge`)*

### Step 3: Local / BSC Deployment & Verification
- **Local Anvil**:
  ```bash
  # Terminal 1
  anvil
  # Terminal 2
  forge script script/Deploy.s.sol:Deploy --rpc-url localhost --broadcast
  ```
- **BSC Testnet (`97`) / Mainnet (`56`)**:
  ```bash
  forge script script/Deploy.s.sol:Deploy --rpc-url bsc_testnet --private-key <PRIVATE_KEY> --broadcast
  forge verify-contract <DEPLOYED_ADDRESS> src/TestContract.sol:TestContract --chain-id 97 --verifier-url "https://api.etherscan.io/v2/api?chainid=97" --etherscan-api-key <ETHERSCAN_API_KEY>
  ```
  *(For BSC Mainnet, use `--rpc-url bsc_mainnet` and `chain-id 56`.)*

---

## 4. Using This Template for Any New Project

1. **Copy this folder** (excluding `node_modules/`, `lib/`, `artifacts/`, `cache/`, `out/`, `forge-cache/`, and `.env`).
2. **Replace `src/TestContract.sol`** with your own contracts.
3. **Write tests** in `test/` using either JS (`*.test.js`), Solidity (`*.t.sol`), or both.
4. **Update `script/deploy.js` / `script/Deploy.s.sol`** with your contract name and constructor arguments.
5. **Need Standard OpenZeppelin Contracts?**
   ```bash
   # Standard ERC-20 / Ownable / AccessControl (works in BOTH Hardhat & Foundry via remappings.txt)
   npm install @openzeppelin/contracts
   ```
   Then import directly in Solidity:
   ```solidity
   import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
   ```

---

## 5. How to Use UUPS Proxy (Already Installed & Ready)

`@openzeppelin/hardhat-upgrades` and `@openzeppelin/contracts-upgradeable` (v5) are **already installed** and enabled in `hardhat.config.js`. Whenever you want an upgradeable contract (so you can update logic without changing the contract address or losing state):

### Step 1: Write an Upgradeable Contract (`src/MyContractV1.sol`)
Follow 3 rules:
- Use `initialize(...)` with `initializer` instead of `constructor(...)` (keep `constructor() { _disableInitializers(); }`).
- Keep `_authorizeUpgrade(address)` protected by `onlyOwner`.
- When creating `V2`, **never reorder or delete V1 state variables**—always append new variables at the bottom.

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Initializable} from "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import {OwnableUpgradeable} from "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";
import {UUPSUpgradeable} from "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";

contract MyContractV1 is Initializable, OwnableUpgradeable, UUPSUpgradeable {
    uint256 public value;

    /// @custom:oz-upgrades-unsafe-allow constructor
    constructor() {
        _disableInitializers();
    }

    function initialize(uint256 initialValue, address initialOwner) external initializer {
        __Ownable_init(initialOwner);
        value = initialValue;
    }

    function _authorizeUpgrade(address newImplementation) internal override onlyOwner {}
}
```

### Step 2: Deploy Proxy (`script/deployProxy.js`)
```js
const { ethers, upgrades } = require("hardhat");

async function main() {
  const [deployer] = await ethers.getSigners();
  const Factory = await ethers.getContractFactory("MyContractV1");
  const proxy = await upgrades.deployProxy(Factory, [100, deployer.address], {
    kind: "uups",
  });
  await proxy.waitForDeployment();

  const proxyAddress = await proxy.getAddress();
  const implAddress = await upgrades.erc1967.getImplementationAddress(proxyAddress);
  console.log("Proxy Address (Permanent):", proxyAddress);
  console.log("Implementation V1:", implAddress);
}

main().catch((e) => {
  console.error(e);
  process.exitCode = 1;
});
```
Run on BSC Testnet:
```bash
npx hardhat run script/deployProxy.js --network bscTestnet
```

### Step 3: Upgrade Later (`script/upgradeProxy.js`)
Save `PROXY_ADDRESS=0x...` in `.env`, write `MyContractV2.sol`, and run:
```js
const { ethers, upgrades } = require("hardhat");

async function main() {
  const proxyAddress = process.env.PROXY_ADDRESS;
  const V2 = await ethers.getContractFactory("MyContractV2");
  await upgrades.upgradeProxy(proxyAddress, V2);
  console.log("Upgraded! Proxy Address stays:", proxyAddress);
}

main().catch((e) => {
  console.error(e);
  process.exitCode = 1;
});
```

### Step 4: Frontend & BscScan Notes
- **Frontend**: Always connect using the **Proxy Address** + the **Implementation's ABI**. After an upgrade, the Proxy Address never changes.
- **BscScan**: Verify the Implementation address (`npm run verify:bsc-testnet -- <IMPL_ADDRESS>`), then open the Proxy address on BscScan → **Code** → **More Options** → **Proxy Checker** → **Verify** → **Save** to enable **Read as Proxy** and **Write as Proxy**.

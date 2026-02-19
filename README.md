# Authorization Vault – Secure Withdrawal System

A reusable and secure **authorization-based Ethereum vault** that allows withdrawals only when a valid off-chain signature is provided.

This project demonstrates how to implement **secure signature verification, replay protection, and domain separation** in Solidity.

---

## Project Overview

Smart contracts managing funds must prevent:

* Unauthorized withdrawals
* Replay attacks
* Cross-contract misuse
* Cross-chain signature reuse

This project implements a **SecureVault** contract that validates off-chain signed authorizations before allowing ETH withdrawals.

The system ensures that:

* Only approved withdrawals are executed
* Each authorization can be used only once
* Signatures are bound to a specific chain and contract

---

## Framework Architecture & Design

The system follows a **modular smart contract architecture**.

### 1️⃣ SecureVault Contract

Responsible for:

* Holding ETH
* Validating withdrawal requests
* Preventing replay attacks

Core function:

```solidity
withdraw(
  address recipient,
  uint256 amount,
  bytes32 authId,
  bytes signature
)
```

---

### 2️⃣ Authorization Verification Logic

The message hash is generated as:

```solidity
keccak256(
  abi.encodePacked(
    block.chainid,
    address(this),
    recipient,
    amount,
    authId
  )
)
```

This ensures:

* ✅ Chain-specific validation
* ✅ Contract-specific validation
* ✅ Unique authorization ID per withdrawal

The contract verifies the signature using `ecrecover`.

---

### 3️⃣ Replay Protection

Each `authId` is tracked in storage.

* If an `authId` is reused → transaction reverts
* Prevents replay attacks

---

## Project Structure

```
authorization-vault/
│
├── contracts/
│   ├── SecureVault.sol
│   └── AuthorizationManager.sol
│
├── scripts/
│   └── deploy.js
│
├── test/
│   └── SecureVault.test.js
│
├── hardhat.config.js
├── package.json
└── README.md
```

---

## Setup and Installation

### 1️⃣ Clone the Repository

```bash
git clone https://github.com/babysowmya/authorization-vault
cd authorization-vault
```

---

### 2️⃣ Install Dependencies

```bash
npm install
```

---

### 3️⃣ Start Local Hardhat Node

```bash
npx hardhat node
```

---

### 4️⃣ Deploy Contracts

```bash
npx hardhat run scripts/deploy.js --network localhost
```

---

## User Guide

### Step 1: Fund the Vault

In Hardhat console:

```bash
npx hardhat console --network localhost
```

Send ETH to the vault:

```javascript
await deployer.sendTransaction({
  to: vaultAddress,
  value: ethers.parseEther("1")
})
```

---

### Step 2: Generate Authorization (Off-Chain)

```javascript
const authId = ethers.keccak256(
  ethers.toUtf8Bytes("withdraw-1")
)

const chainId = (await ethers.provider.getNetwork()).chainId

const messageHash = ethers.solidityPackedKeccak256(
  ["uint256","address","address","uint256","bytes32"],
  [chainId, vaultAddress, recipient, amount, authId]
)

const signature = await deployer.signMessage(
  ethers.getBytes(messageHash)
)
```

---

### Step 3: Execute Withdrawal

```javascript
await vault.withdraw(recipient, amount, authId, signature)
```

If valid:

* ETH is transferred
* `authId` is marked as used

---

## Sample Security Validations

The contract correctly handles:

### ✅ Successful withdrawal

Valid signature + unused `authId`

### ❌ Invalid signature

Transaction reverts with `"Invalid signature"`

### ❌ Replay attack

Reverts with `"Authorization already used"`

### ❌ Insufficient balance

Reverts with `"Insufficient balance"`

---

## Security Features

* Off-chain signature verification
* Domain separation (`chainId` + contract address)
* Replay protection via `authId` tracking
* Balance validation before transfer
* Uses Solidity best practices inspired by OpenZeppelin

---

## Author

**Sunkara Sowmya**
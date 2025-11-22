# Balancer V2 Oracle Manipulation - Proof of Concept

This repository contains a complete Proof of Concept (PoC) demonstrating a critical economic vulnerability in protocols that rely on Balancer V2 pools for on-chain spot price data. It proves that an attacker can successfully execute a flash loan from the Balancer V2 Vault, which is the prerequisite for manipulating pool prices within a single atomic transaction.

**Author:** Maeen Ahmed Qasem Al-Gumaei
**Date:** November 22, 2025
**Security Finding:** This PoC is part of a vulnerability report submitted to Balancer via Immunefi.

---

## Repository Structure

*   `VULNERABILITY_REPORT.md`: The full, detailed security report outlining the vulnerability, impact, and mitigation strategies.
*   `contracts/MaliciousAttacker.sol`: The smart contract designed to request and receive a flash loan from the Balancer V2 Vault.
*   `scripts/final-flashloan-attack.js`: A Hardhat script to deploy the attacker contract and trigger the flash loan on a forked mainnet environment.

---

## How to Reproduce the Vulnerability

These steps will guide you through executing the PoC and validating the core attack vector.

### Prerequisites
*   Node.js (v16+ recommended)
*   Yarn or npm
*   An Ethereum Mainnet RPC URL (e.g., from Alchemy or Infura) to enable forking.

### Step-by-Step Instructions

1.  **Clone the Repository:**
    ```bash
    git clone https://github.com/MaeenAhmed/balancer-v2-oracle-poc.git
    cd balancer-v2-oracle-poc
    ```

2.  **Install Dependencies:**
    This PoC uses Hardhat. Install the necessary libraries.
    ```bash
    npm install --save-dev hardhat @nomiclabs/hardhat-ethers ethers
    ```

3.  **Compile Contracts:**
    Compile the Solidity contracts, including our attacker contract.
    ```bash
    npx hardhat compile
    ```

4.  **Start the Local Forked Network:**
    Open a terminal and run the following command. This will start a local node that simulates the Ethereum mainnet. **Remember to replace `YOUR_API_KEY` with your actual RPC key.**
    ```bash
    npx hardhat node --fork https://eth-mainnet.g.alchemy.com/v2/YOUR_API_KEY --fork-block-number 18635000
    ```
    *Keep this terminal running. It is your local blockchain.*

5.  **Execute the PoC Script:**
    Open a **second terminal**. Run the execution script, targeting the local network you just started.
    ```bash
    npx hardhat run scripts/final-flashloan-attack.js --network localhost
    ```

### Expected Outcome

If the execution is successful, the script will print a series of log messages, culminating in the final success message:

```
======================================================
✅ PoC SUCCESSFUL: Flash loan executed and repaid!
======================================================
```
This output confirms that the Proof of Concept has worked as intended, validating the core premise of the security report.
```

---
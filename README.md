# DripManager (The Vault)

The **DripManager** (often referred to as "The Vault") is the central financial gateway for the Tidal Protocol ecosystem. It serves as a specialized adapter for the [Drips Protocol v2](https://www.drips.network/), enabling projects to manage continuous streaming assets by converting them into discrete, claimable reward pools.

---

## 🌊 Architecture Deep Dive

The DripManager is designed around the **Adapter Pattern**. Its primary purpose is to translate the "push-based" continuous streaming model of Drips into a "pull-based" discrete rewards model required by the TidalDistributor.

### System Flow & Component Interaction
```mermaid
graph TD
    subgraph "External Ecosystem"
        SP[Sponsors] -->|Stream ERC20| DH[Drips Hub V2]
    end

    subgraph "Tidal Protocol: The Vault (DripManager)"
        DH -->|receiveDrips| DM[DripManager]
        DM -->|Holds| BAL[Liquid Balance]
    end

    subgraph "Tidal Protocol: Distribution"
        TD[TidalDistributor] -->|withdrawToDistributor| DM
        TD -->|Distribute| USERS[Contributors / Waves]
    end

    subgraph "Governance"
        ADMIN[Admin/Multisig] -->|Set Distributor| DM
    end
```

### Key Architectural Decisions
- **Separation of Concerns**: The Vault does not know *how* funds are distributed; it only knows *where* they come from (Drips) and *who* is authorized to move them (TidalDistributor).
- **Passive Receiver**: The contract does not automatically harvest funds. Harvesting is an external trigger, allowing for gas-efficient timing (e.g., harvesting once per Wave).
- **Atomic Transfers**: Funds are moved to the Distributor only when requested, ensuring the Vault remains the primary source of truth for "unclaimed" project capital.

---

## 🛠 Smart Contract API

### Core Functions

#### `harvestStreamingFunds(address token)`
Pulls all accumulated streaming funds for the configured `dripAccountId` from the Drips Hub into this contract.
- **Parameters**: `token` (address of the ERC20 to harvest).
- **Returns**: `received` (uint256 amount actually pulled).
- **Logic Snippet**:
  ```solidity
  function harvestStreamingFunds(address token) external returns (uint256 received) {
      received = hub.receiveDrips(dripAccountId, token);
      emit FundsHarvested(token, received);
  }
  ```

#### `withdrawToDistributor(address token, uint256 amount)`
Moves liquid funds from the Vault to the `TidalDistributor`.
- **Authorization**: Only the address stored in `tidalDistributor` can call this.
- **Safety**: Uses low-level calls (or SafeERC20) to ensure compatibility with various token standards.

#### `setTidalDistributor(address _distributor)`
Links the Vault to a specific distribution logic.
- **Authorization**: Only `admin`.
- **Frequency**: Typically set once during deployment or migration.

### Events
- `FundsHarvested(address indexed token, uint256 amount)`: Emitted when funds are pulled from Drips.
- `TidalDistributorUpdated(address indexed newDistributor)`: Emitted when the distribution target is changed.

---

## 🔐 Security & Risk Assessment

### Trust Model
1.  **Immutable Links**: The `hub` and `dripAccountId` are immutable. This ensures the Vault cannot be "re-pointed" to a different Drips profile after deployment.
2.  **Access Control**: Uses a custom `regulatory` modifier for administrative actions and strict address checks for withdrawals.
3.  **No Logic Upgradability**: The Vault is a non-upgradeable contract, ensuring that the financial logic remains constant and predictable.

### Risk Mitigation
- **Streaming Lag**: Harvesting depends on the Drips Protocol state. If the Drips Hub experiences issues, harvesting may be delayed.
- **Token Compatibility**: While the Vault supports standard ERC20s, tokens with "fee-on-transfer" or "rebasing" mechanisms should be handled with caution by the Distributor.

---

## 🔌 Integration Guide for TidalDistributor

The `TidalDistributor` should interact with the Vault using the following pattern:

1.  **Check Balance**: Ensure the Vault has sufficient liquid funds (harvested).
2.  **Request Withdrawal**: Call `withdrawToDistributor(token, amount)`.
3.  **Process Rewards**: Once funds are in the Distributor, execute the wave payout logic.

```javascript
// Example interaction logic
const vaultBalance = await token.balanceOf(vaultAddress);
if (vaultBalance >= requiredAmount) {
    await distributor.requestFundsFromVault(tokenAddress, requiredAmount);
}
```

---

## 🚀 Development & Deployment

### Setup
```bash
npm install
```

### Test Suite
The test suite uses a `MockDripsHub` to simulate protocol behavior without needing mainnet forks.
```bash
npx hardhat test
```

### Gas Considerations
Harvesting involves reading and updating state in the Drips Hub. It is recommended to harvest in bulk (e.g., weekly or at the end of a Wave) to minimize gas overhead for sponsors and admins.

---

## 📄 License
This project is licensed under the MIT License.

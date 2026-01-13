# TidalTrade

Marine economy synthetic protocol tracking fisheries, shipping logistics, and blue sector innovation through on-chain asset tokenization.

## Overview

TidalTrade is a decentralized protocol built on the Stacks blockchain that enables the tokenization and management of marine economy assets. The protocol provides a transparent, immutable infrastructure for representing real-world blue sector assets on-chain, facilitating investment, tracking, and governance of marine economic activities.

## Features

### Asset Tokenization
- Register and tokenize marine economy assets across three sectors: fisheries, shipping logistics, and blue sector innovation
- Define custom token supplies and value-per-token metrics for each asset
- Support for metadata URIs to link off-chain documentation and data
- Real-time asset status management (active, inactive, retired)

### Asset Management
- Transfer asset tokens between participants
- Update asset valuations through authorized operators
- Operator delegation system for distributed asset management
- Comprehensive asset registry with ownership tracking

### Portfolio Tracking
- Automated user portfolio calculation and updates
- Sector-level statistics and analytics
- Track total value locked (TVL) in the protocol
- Individual asset balance and valuation queries

### Governance Token
- Native TidalTrade (TIDAL) fungible token for governance and utility
- Owner-controlled minting mechanism
- Standard token transfer functionality
- Protocol-wide controls and administrative functions

### Security Features
- Owner-only administrative controls
- Asset-level authorization system
- Protocol enable/disable emergency controls
- Comprehensive error handling and validation

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity v3
- **Token Standard**: SIP-010 compatible fungible token
- **Contract Version**: 1.0.0

### Supported Sectors

1. **Fisheries (SECTOR-FISHERIES)**: Commercial fishing operations, aquaculture, and sustainable fishery management
2. **Shipping (SECTOR-SHIPPING)**: Maritime logistics, cargo operations, and shipping infrastructure
3. **Innovation (SECTOR-INNOVATION)**: Blue technology, marine research, and sustainable ocean initiatives

### Asset States

- **Active (STATUS-ACTIVE)**: Asset is operational and tradeable
- **Inactive (STATUS-INACTIVE)**: Asset is temporarily suspended
- **Retired (STATUS-RETIRED)**: Asset is permanently retired

## Installation

### Prerequisites

- Node.js v18 or higher
- Clarinet v2.0 or higher
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd TidalTrade
```

2. Install dependencies:
```bash
cd TidalTrade_contract
npm install
```

3. Verify contract syntax:
```bash
clarinet check
```

4. Run tests:
```bash
npm test
```

## Usage Examples

### Initialize a Sector

Before registering assets, initialize sector statistics:

```clarity
(contract-call? .TidalTrade initialize-sector u1) ;; Initialize Fisheries sector
```

### Register a Marine Asset

Create a new tokenized asset in the fisheries sector:

```clarity
(contract-call? .TidalTrade register-asset
  u1                                    ;; sector: SECTOR-FISHERIES
  "Pacific Tuna Fleet"                  ;; name
  u1000000                              ;; token-supply: 1,000,000 tokens
  u100                                   ;; value-per-token: 100 micro-STX
  (some "ipfs://QmX...metadata")        ;; metadata-uri
)
```

### Transfer Asset Tokens

Transfer ownership of asset tokens to another user:

```clarity
(contract-call? .TidalTrade transfer-asset-tokens
  u1                                    ;; asset-id
  u5000                                  ;; amount: 5,000 tokens
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM ;; recipient
)
```

### Authorize an Operator

Delegate management permissions to a trusted operator:

```clarity
(contract-call? .TidalTrade authorize-operator
  u1                                    ;; asset-id
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG ;; operator principal
)
```

### Update Asset Value

Authorized users can update the per-token valuation:

```clarity
(contract-call? .TidalTrade update-asset-value
  u1                                    ;; asset-id
  u150                                   ;; new-value-per-token
)
```

### Query Asset Information

Retrieve complete asset details:

```clarity
(contract-call? .TidalTrade get-asset-info u1)
```

### Check User Portfolio

View aggregated portfolio statistics:

```clarity
(contract-call? .TidalTrade get-user-portfolio 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Query Protocol Statistics

Get total value locked:

```clarity
(contract-call? .TidalTrade get-total-value-locked)
```

Get sector-specific statistics:

```clarity
(contract-call? .TidalTrade get-sector-stats u1) ;; Fisheries sector
```

## Contract Functions Documentation

### Public Functions

#### Administrative Functions

**initialize-sector**
```clarity
(initialize-sector (sector uint))
```
Initializes statistics tracking for a sector. Owner-only function.

**set-protocol-enabled**
```clarity
(set-protocol-enabled (enabled bool))
```
Enables or disables the entire protocol. Owner-only emergency function.

**mint-tidal-tokens**
```clarity
(mint-tidal-tokens (amount uint) (recipient principal))
```
Mints TidalTrade governance tokens. Owner-only function.

#### Asset Management Functions

**register-asset**
```clarity
(register-asset
  (sector uint)
  (name (string-ascii 50))
  (token-supply uint)
  (value-per-token uint)
  (metadata-uri (optional (string-ascii 256)))
)
```
Registers a new marine economy asset. Returns the new asset ID.

**transfer-asset-tokens**
```clarity
(transfer-asset-tokens
  (asset-id uint)
  (amount uint)
  (recipient principal)
)
```
Transfers asset tokens from sender to recipient. Updates portfolios automatically.

**update-asset-value**
```clarity
(update-asset-value
  (asset-id uint)
  (new-value-per-token uint)
)
```
Updates the per-token value. Requires owner or operator authorization.

**update-asset-status**
```clarity
(update-asset-status
  (asset-id uint)
  (new-status uint)
)
```
Changes asset status. Requires owner or operator authorization.

**authorize-operator**
```clarity
(authorize-operator
  (asset-id uint)
  (operator principal)
)
```
Grants operator permissions to a principal. Owner-only function.

**revoke-operator**
```clarity
(revoke-operator
  (asset-id uint)
  (operator principal)
)
```
Revokes operator permissions. Owner-only function.

#### Token Functions

**transfer-tidal-tokens**
```clarity
(transfer-tidal-tokens
  (amount uint)
  (sender principal)
  (recipient principal)
)
```
Transfers TidalTrade governance tokens between accounts.

### Read-Only Functions

**get-asset-info**
```clarity
(get-asset-info (asset-id uint))
```
Returns complete asset information including owner, sector, supply, value, and status.

**get-asset-balance**
```clarity
(get-asset-balance (asset-id uint) (holder principal))
```
Returns the token balance for a specific holder of an asset.

**get-asset-total-value**
```clarity
(get-asset-total-value (asset-id uint) (holder principal))
```
Calculates the total value of an asset holding (balance * value-per-token).

**is-authorized-operator**
```clarity
(is-authorized-operator (asset-id uint) (operator principal))
```
Checks if a principal has operator permissions for an asset.

**get-sector-stats**
```clarity
(get-sector-stats (sector uint))
```
Returns aggregated statistics for a sector including total assets, value, and active asset count.

**get-user-portfolio**
```clarity
(get-user-portfolio (user principal))
```
Returns user portfolio summary including total assets, value, and last activity block.

**get-asset-nonce**
```clarity
(get-asset-nonce)
```
Returns the current asset ID counter.

**get-total-value-locked**
```clarity
(get-total-value-locked)
```
Returns the total value locked across all assets in the protocol.

**is-protocol-enabled**
```clarity
(is-protocol-enabled)
```
Returns the current protocol enabled status.

**get-tidal-balance**
```clarity
(get-tidal-balance (account principal))
```
Returns the TidalTrade token balance for an account.

**get-tidal-supply**
```clarity
(get-tidal-supply)
```
Returns the total supply of TidalTrade tokens.

### Error Codes

- `u100` - err-owner-only: Function restricted to contract owner
- `u101` - err-not-found: Asset not found
- `u102` - err-unauthorized: Caller lacks required authorization
- `u103` - err-already-exists: Resource already exists
- `u104` - err-invalid-amount: Amount must be greater than zero
- `u105` - err-insufficient-balance: Insufficient token balance
- `u106` - err-asset-inactive: Asset is not in active status
- `u107` - err-invalid-sector: Sector ID is not valid

## Development

### Project Structure

```
TidalTrade/
├── TidalTrade_contract/
│   ├── contracts/
│   │   └── TidalTrade.clar          # Main smart contract
│   ├── tests/
│   │   └── TidalTrade.test.ts       # Test suite
│   ├── settings/
│   │   ├── Devnet.toml              # Development network config
│   │   ├── Testnet.toml             # Testnet configuration
│   │   └── Mainnet.toml             # Mainnet configuration
│   ├── Clarinet.toml                # Clarinet project configuration
│   └── package.json                 # Node dependencies
└── README.md                        # This file
```

### Running Tests

Execute the full test suite:

```bash
npm test
```

Run tests with coverage and cost analysis:

```bash
npm run test:report
```

Watch mode for continuous testing:

```bash
npm run test:watch
```

### Testing in Console

Start the Clarinet console for interactive testing:

```bash
clarinet console
```

Example console commands:

```clarity
;; Get deployer address
::get_accounts_info

;; Call contract function
(contract-call? .TidalTrade register-asset u1 "Test Asset" u1000 u50 none)

;; Check asset info
(contract-call? .TidalTrade get-asset-info u1)
```

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. Verify deployment:
```bash
clarinet deployments check --testnet
```

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml` with production parameters

2. Audit the contract thoroughly before deployment

3. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

4. Review the deployment plan carefully

5. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

6. Verify contract deployment on Stacks explorer

### Post-Deployment Steps

1. Initialize all three sectors:
```clarity
(contract-call? .TidalTrade initialize-sector u1) ;; Fisheries
(contract-call? .TidalTrade initialize-sector u2) ;; Shipping
(contract-call? .TidalTrade initialize-sector u3) ;; Innovation
```

2. Mint initial governance token supply if required

3. Configure monitoring and alerting for contract events

4. Document the deployed contract address for frontend integration

## Security Notes

### Access Control

- **Contract Owner**: The deploying principal has exclusive rights to:
  - Initialize sectors
  - Mint TidalTrade governance tokens
  - Enable/disable the protocol

- **Asset Owners**: Principals who register assets can:
  - Authorize/revoke operators
  - Update asset values and status (or delegate to operators)

- **Operators**: Authorized principals can:
  - Update asset values
  - Change asset status

### Best Practices

1. **Operator Management**: Only authorize trusted operators and review permissions regularly

2. **Asset Registration**: Validate all parameters before registering assets, especially token supply and value calculations to prevent overflow

3. **Metadata URIs**: Use decentralized storage (IPFS, Arweave) for asset metadata to ensure permanence

4. **Value Updates**: Implement governance or oracle mechanisms for fair value updates in production environments

5. **Testing**: Thoroughly test all asset operations on devnet and testnet before mainnet deployment

6. **Emergency Controls**: The protocol-enabled flag provides an emergency stop mechanism if critical issues are discovered

### Audit Recommendations

Before mainnet deployment, consider:

- Professional smart contract audit by Clarity security experts
- Economic model review for token supply and valuation mechanisms
- Stress testing with high transaction volumes
- Review of operator permission model for potential abuse vectors
- Verification of arithmetic operations to prevent overflow/underflow

### Known Limitations

- Asset token transfers do not emit events; consider implementing a notification system at the application layer
- No built-in price oracle; asset values must be updated manually by authorized parties
- The protocol does not enforce sector-specific validation rules beyond the sector ID
- No built-in dispute resolution mechanism for valuation disagreements

## License

This project is provided as-is for marine economy asset tokenization purposes.

## Contributing

Contributions are welcome. Please submit issues and pull requests through the project repository.

## Support

For technical questions and support, please open an issue in the project repository.

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language.

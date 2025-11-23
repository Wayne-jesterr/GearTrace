# GearTrace

A blockchain-based NFT tracking system for automotive parts that enables instant authentication and rapid recall management on the Stacks blockchain.

## Overview

GearTrace assigns a unique NFT to each auto part, creating an immutable on-chain record for tracking, authentication, and recall management. This smart contract solution provides manufacturers, distributors, and consumers with a transparent and tamper-proof system for managing automotive part lifecycles.

## Features

- **NFT-Based Part Tracking**: Each auto part receives a unique NFT with comprehensive metadata
- **Manufacturer Authorization**: Role-based access control for authorized manufacturers
- **Instant Authentication**: Verify part authenticity through on-chain records
- **Recall Management**: Issue and clear recalls with timestamped reasons
- **Verification History**: Track authentication attempts and verifications over time
- **Ownership Transfer**: Securely transfer part ownership between parties
- **Immutable Records**: Leverage blockchain technology for tamper-proof part history

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Clarity Version**: 3
- **Epoch**: Latest
- **Contract Name**: GearTrace
- **Token Type**: Non-Fungible Token (NFT)

## Project Structure

```
.
├── GearTrace_contract/
│   ├── contracts/
│   │   └── GearTrace.clar          # Main smart contract
│   ├── settings/
│   │   ├── Devnet.toml             # Development network configuration
│   │   ├── Testnet.toml            # Testnet configuration
│   │   └── Mainnet.toml            # Mainnet configuration
│   ├── Clarinet.toml               # Clarinet project configuration
│   ├── package.json                # Node.js dependencies
│   └── tsconfig.json               # TypeScript configuration
└── README.md                       # Project documentation
```

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) - For interacting with deployed contracts

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd GearTrace
```

2. Navigate to the contract directory:
```bash
cd GearTrace_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the installation:
```bash
clarinet --version
```

## Development

### Running Tests

Execute the test suite using Clarinet:

```bash
clarinet test
```

### Console Testing

Launch the Clarinet console for interactive testing:

```bash
clarinet console
```

### Check Contract

Verify contract syntax and type checking:

```bash
clarinet check
```

## Contract Functions

### Public Functions

#### initialize
```clarity
(initialize)
```
Initialize the contract and set the contract owner as an authorized manufacturer. Must be called by the contract owner.

**Returns**: `(ok bool)`

#### add-manufacturer
```clarity
(add-manufacturer (manufacturer principal))
```
Add a new authorized manufacturer. Only callable by the contract owner.

**Parameters**:
- `manufacturer`: Principal address of the manufacturer to authorize

**Returns**: `(ok bool)`

**Errors**: `err-owner-only (u100)`

#### remove-manufacturer
```clarity
(remove-manufacturer (manufacturer principal))
```
Remove an authorized manufacturer. Only callable by the contract owner.

**Parameters**:
- `manufacturer`: Principal address of the manufacturer to remove

**Returns**: `(ok bool)`

**Errors**: `err-owner-only (u100)`

#### mint-part
```clarity
(mint-part (part-number (string-ascii 50))
           (manufacturer (string-ascii 100))
           (manufacture-date uint)
           (category (string-ascii 50))
           (serial-number (string-ascii 100))
           (recipient principal))
```
Mint a new auto part NFT. Only callable by authorized manufacturers.

**Parameters**:
- `part-number`: Part identification number (max 50 characters)
- `manufacturer`: Manufacturer name (max 100 characters)
- `manufacture-date`: Manufacturing date (block height or timestamp)
- `category`: Part category (max 50 characters)
- `serial-number`: Unique serial number (max 100 characters)
- `recipient`: Principal address to receive the NFT

**Returns**: `(ok uint)` - The new part ID

**Errors**: `err-not-authorized (u103)`

#### transfer-part
```clarity
(transfer-part (part-id uint) (sender principal) (recipient principal))
```
Transfer an auto part NFT from sender to recipient.

**Parameters**:
- `part-id`: ID of the part to transfer
- `sender`: Current owner's principal address
- `recipient`: Recipient's principal address

**Returns**: `(ok bool)`

**Errors**: `err-not-authorized (u103)`

#### issue-recall
```clarity
(issue-recall (part-id uint) (reason (string-utf8 500)))
```
Issue a recall for a specific part. Only callable by authorized manufacturers.

**Parameters**:
- `part-id`: ID of the part to recall
- `reason`: Reason for the recall (max 500 characters)

**Returns**: `(ok bool)`

**Errors**:
- `err-not-found (u101)`
- `err-not-authorized (u103)`
- `err-already-recalled (u105)`

#### clear-recall
```clarity
(clear-recall (part-id uint))
```
Clear a recall for a specific part. Only callable by authorized manufacturers.

**Parameters**:
- `part-id`: ID of the part to clear recall

**Returns**: `(ok bool)`

**Errors**:
- `err-not-found (u101)`
- `err-not-authorized (u103)`

#### verify-part
```clarity
(verify-part (part-id uint) (verified bool))
```
Add a verification record for a part. Can be called by anyone.

**Parameters**:
- `part-id`: ID of the part to verify
- `verified`: Verification result (true/false)

**Returns**: `(ok bool)`

**Errors**: `err-not-found (u101)`

### Read-Only Functions

#### get-part-details
```clarity
(get-part-details (part-id uint))
```
Retrieve complete details for a specific part.

**Returns**: `(ok (optional {...}))` - Part metadata including part-number, manufacturer, manufacture-date, category, serial-number, is-recalled, recall-date, and recall-reason

#### get-part-owner
```clarity
(get-part-owner (part-id uint))
```
Get the current owner of a part NFT.

**Returns**: `(ok (optional principal))`

#### is-part-recalled
```clarity
(is-part-recalled (part-id uint))
```
Check if a part is currently recalled.

**Returns**: `(ok bool)`

**Errors**: `err-not-found (u101)`

#### get-recall-info
```clarity
(get-recall-info (part-id uint))
```
Get detailed recall information for a part.

**Returns**: `(ok {...})` - Object containing is-recalled, recall-date, and recall-reason

**Errors**: `err-not-found (u101)`

#### is-authorized-manufacturer
```clarity
(is-authorized-manufacturer (manufacturer principal))
```
Check if an address is an authorized manufacturer.

**Returns**: `(ok bool)`

#### get-verification-history
```clarity
(get-verification-history (part-id uint))
```
Get the complete verification history for a part (up to 50 entries).

**Returns**: `(ok (optional (list {...})))` - List of verification records with verifier, timestamp, and verified status

#### get-last-part-id
```clarity
(get-last-part-id)
```
Get the ID of the last minted part.

**Returns**: `(ok uint)`

#### get-contract-owner
```clarity
(get-contract-owner)
```
Get the contract owner's principal address.

**Returns**: `(ok principal)`

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation can only be performed by contract owner |
| u101 | err-not-found | Part ID does not exist |
| u102 | err-already-exists | Resource already exists |
| u103 | err-not-authorized | Caller is not authorized for this operation |
| u104 | err-invalid-part | Invalid part data |
| u105 | err-already-recalled | Part is already recalled |

## Usage Examples

### Example 1: Initialize Contract and Add Manufacturer

```clarity
;; Initialize the contract (contract owner only)
(contract-call? .GearTrace initialize)

;; Add a new authorized manufacturer
(contract-call? .GearTrace add-manufacturer 'SP2ABC...)
```

### Example 2: Mint a New Auto Part

```clarity
;; Authorized manufacturer mints a new part
(contract-call? .GearTrace mint-part
    "BRK-12345"                    ;; part-number
    "Acme Brake Manufacturing"     ;; manufacturer
    u1700000000                    ;; manufacture-date
    "Brake Pad"                    ;; category
    "SN-2024-001"                  ;; serial-number
    'SP2XYZ...                     ;; recipient
)
;; Returns: (ok u1)
```

### Example 3: Check Part Details

```clarity
;; Get complete part information
(contract-call? .GearTrace get-part-details u1)

;; Check if part is recalled
(contract-call? .GearTrace is-part-recalled u1)

;; Get current owner
(contract-call? .GearTrace get-part-owner u1)
```

### Example 4: Issue and Clear Recalls

```clarity
;; Issue a recall (authorized manufacturer only)
(contract-call? .GearTrace issue-recall u1
    u"Critical safety issue: brake pad material defect detected in batch 2024-Q1")

;; Clear a recall after issue is resolved
(contract-call? .GearTrace clear-recall u1)
```

### Example 5: Verify Part Authenticity

```clarity
;; Anyone can add a verification record
(contract-call? .GearTrace verify-part u1 true)

;; View verification history
(contract-call? .GearTrace get-verification-history u1)
```

### Example 6: Transfer Part Ownership

```clarity
;; Transfer part from current owner to new owner
(contract-call? .GearTrace transfer-part
    u1                  ;; part-id
    tx-sender          ;; sender (must be current owner)
    'SP2NEW...         ;; recipient
)
```

## Deployment Guide

### Deploying to Testnet

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. Verify deployment:
```bash
clarinet deployments check --testnet
```

### Deploying to Mainnet

1. Review and update `settings/Mainnet.toml`

2. Ensure thorough testing on testnet before mainnet deployment

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

4. Initialize the contract after deployment:
```clarity
(contract-call? .GearTrace initialize)
```

### Post-Deployment Checklist

- [ ] Call `initialize` function to set up contract owner
- [ ] Add authorized manufacturers using `add-manufacturer`
- [ ] Test minting functionality with a test part
- [ ] Verify all read-only functions return expected data
- [ ] Document contract address for frontend integration
- [ ] Set up monitoring for contract events

## Security Considerations

### Access Control

- **Contract Owner**: Only the contract owner can add/remove authorized manufacturers
- **Authorized Manufacturers**: Only authorized manufacturers can mint parts and issue/clear recalls
- **Public Functions**: Part verification and read-only functions are accessible to everyone
- **Transfer Restrictions**: Only the current owner can initiate a transfer

### Best Practices

1. **Manufacturer Authorization**: Carefully vet manufacturers before authorization
2. **Recall Management**: Document recall reasons thoroughly for transparency
3. **Data Validation**: Validate all input data before minting parts
4. **Regular Audits**: Periodically review authorized manufacturers list
5. **Verification History**: Monitor verification patterns for suspicious activity
6. **Immutability**: Remember that blockchain records are permanent - verify data before submission

### Known Limitations

- Maximum 50 verification history entries per part
- String length limits: part-number (50), manufacturer (100), category (50), serial-number (100), recall-reason (500)
- Recalls cannot be deleted, only cleared (maintains history integrity)
- No batch operations - each part must be minted individually

## Integration

### Frontend Integration

Connect to the GearTrace contract using Stacks.js:

```javascript
import { openContractCall } from '@stacks/connect';

// Example: Mint a new part
const mintPart = async () => {
  await openContractCall({
    contractAddress: 'SP2...',
    contractName: 'GearTrace',
    functionName: 'mint-part',
    functionArgs: [
      stringAsciiCV('BRK-12345'),
      stringAsciiCV('Acme Brake Manufacturing'),
      uintCV(1700000000),
      stringAsciiCV('Brake Pad'),
      stringAsciiCV('SN-2024-001'),
      principalCV('SP2XYZ...')
    ],
  });
};
```

### API Integration

Use the Stacks API to query contract data:

```bash
# Get part details
curl https://api.mainnet.hiro.so/v2/contracts/call-read/SP.../GearTrace/get-part-details \
  -H 'Content-Type: application/json' \
  -d '{"arguments": ["0x0100000000000000000000000000000001"]}'
```

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with a clear description

## License

This project is provided as-is for educational and commercial use. Please review the license file for details.

## Support

For questions, issues, or feature requests:

- Open an issue in the repository
- Review existing documentation
- Check Stacks and Clarity documentation at https://docs.stacks.co

## Acknowledgments

Built with:
- [Stacks Blockchain](https://www.stacks.co/)
- [Clarity Language](https://clarity-lang.org/)
- [Clarinet](https://github.com/hirosystems/clarinet)

---

**Note**: This smart contract handles critical automotive part tracking. Ensure thorough testing and security audits before production deployment.
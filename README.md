# FoodSecurity Smart Contract

A decentralized protocol for tracking agricultural development grants and yield improvements on the Stacks blockchain.

## Overview

FoodSecurity is a Clarity smart contract that enables transparent tracking of agricultural grants and farmer performance. The platform helps organizations monitor the effectiveness of agricultural development initiatives by recording baseline yields, target goals, and actual performance over time.

## Features

- **Grant Management**: Create and track agricultural development grants for farmers
- **Yield Tracking**: Record crop yields over time with timestamps and notes
- **Performance Analytics**: Calculate yield improvement percentages automatically
- **Multi-Grant Support**: Each farmer can receive and manage up to 20 grants
- **Access Control**: Role-based permissions for grant administrators and farmers
- **Transparent Records**: All data stored immutably on the Stacks blockchain

## Contract Functions

### Public Functions

#### `create-grant`
Creates a new agricultural development grant.

**Parameters:**
- `farmer` (principal): The farmer's wallet address
- `amount` (uint): Grant amount in micro-STX
- `crop-type` (string-ascii 50): Type of crop (e.g., "Rice", "Maize")
- `land-size` (uint): Size of farmland in hectares
- `baseline-yield` (uint): Current yield in kg/hectare
- `target-yield` (uint): Target yield in kg/hectare

**Returns:** Grant ID (uint)

**Access:** Contract owner only

**Example:**
```clarity
(contract-call? .foodsecurity create-grant 
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
  u1000000
  "Maize"
  u10
  u2000
  u3500)
```

#### `record-yield`
Records a new yield measurement for a grant.

**Parameters:**
- `grant-id` (uint): The grant identifier
- `yield-amount` (uint): Measured yield in kg/hectare
- `notes` (string-ascii 200): Optional notes about the harvest

**Returns:** Record ID (uint)

**Access:** Grant recipient (farmer) only

**Example:**
```clarity
(contract-call? .foodsecurity record-yield 
  u1
  u3200
  "Good rainfall this season")
```

#### `deactivate-grant`
Deactivates a grant (prevents new yield records).

**Parameters:**
- `grant-id` (uint): The grant to deactivate

**Returns:** Boolean (true)

**Access:** Contract owner only

#### `reactivate-grant`
Reactivates a previously deactivated grant.

**Parameters:**
- `grant-id` (uint): The grant to reactivate

**Returns:** Boolean (true)

**Access:** Contract owner only

### Read-Only Functions

#### `get-grant`
Retrieves complete grant information.

**Parameters:**
- `grant-id` (uint): Grant identifier

**Returns:** Grant data or none

**Example:**
```clarity
(contract-call? .foodsecurity get-grant u1)
```

#### `get-farmer-grants`
Lists all grant IDs for a specific farmer.

**Parameters:**
- `farmer` (principal): Farmer's wallet address

**Returns:** List of grant IDs

#### `get-yield-record`
Retrieves a specific yield record.

**Parameters:**
- `grant-id` (uint): Grant identifier
- `record-id` (uint): Record identifier

**Returns:** Yield record data or none

#### `get-record-count`
Gets the total number of yield records for a grant.

**Parameters:**
- `grant-id` (uint): Grant identifier

**Returns:** Record count object

#### `calculate-improvement`
Calculates percentage yield improvement from baseline.

**Parameters:**
- `grant-id` (uint): Grant identifier

**Returns:** Improvement percentage (0-100+)

**Example:**
```clarity
(contract-call? .foodsecurity calculate-improvement u1)
;; Returns (ok u60) for 60% improvement
```

## Data Structures

### Grant Object
```clarity
{
  farmer: principal,
  amount: uint,
  crop-type: (string-ascii 50),
  land-size: uint,
  baseline-yield: uint,
  target-yield: uint,
  current-yield: uint,
  active: bool,
  granted-at: uint
}
```

### Yield Record Object
```clarity
{
  yield-amount: uint,
  recorded-at: uint,
  notes: (string-ascii 200)
}
```

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action requires contract owner privileges |
| u101 | err-not-found | Grant or record not found |
| u102 | err-already-exists | Resource already exists |
| u103 | err-invalid-amount | Amount must be greater than zero |
| u104 | err-unauthorized | Caller not authorized for this action |
| u105 | err-grant-not-active | Grant is deactivated |

## Deployment

### Prerequisites
- Stacks CLI installed
- Stacks wallet with STX for deployment
- Clarinet for local testing (optional)

### Deploy to Testnet
```bash
stx deploy_contract foodsecurity foodsecurity.clar --testnet
```

### Deploy to Mainnet
```bash
stx deploy_contract foodsecurity foodsecurity.clar --mainnet
```

## Usage Examples

### Creating a Grant
```clarity
;; As contract owner
(contract-call? .foodsecurity create-grant 
  'ST1FARMER123...
  u5000000  ;; 5 STX
  "Rice"
  u15       ;; 15 hectares
  u1800     ;; 1800 kg/hectare baseline
  u2800)    ;; 2800 kg/hectare target
```

### Recording Yields
```clarity
;; As farmer, record first harvest
(contract-call? .foodsecurity record-yield 
  u1
  u2100
  "Applied improved fertilizer")

;; Record second harvest
(contract-call? .foodsecurity record-yield 
  u1
  u2650
  "Implemented drip irrigation")
```

### Checking Progress
```clarity
;; Check improvement percentage
(contract-call? .foodsecurity calculate-improvement u1)
;; Returns (ok u47) = 47% improvement

;; Get full grant details
(contract-call? .foodsecurity get-grant u1)

;; Get all farmer's grants
(contract-call? .foodsecurity get-farmer-grants 'ST1FARMER123...)
```

## Testing

Use Clarinet for comprehensive testing:

```bash
clarinet test
```

Example test case:
```clarity
(define-public (test-grant-creation)
  (let
    ((result (contract-call? .foodsecurity create-grant 
      tx-sender u1000000 "Wheat" u20 u1500 u2500)))
    (asserts! (is-ok result) (err u999))
    (ok true)))
```

## Security Considerations

- **Access Control**: Only contract owner can create grants; only farmers can record their own yields
- **Immutability**: All records are permanent and cannot be deleted
- **Data Validation**: Input validation prevents invalid grants (zero amounts, etc.)
- **Grant Limits**: Farmers limited to 20 grants to prevent storage abuse

## Use Cases

1. **NGO Agricultural Programs**: Track impact of development grants
2. **Government Subsidy Programs**: Monitor farmer performance and fund allocation
3. **Microfinance Institutions**: Assess farmer creditworthiness based on yield history
4. **Agricultural Cooperatives**: Share performance data among members
5. **Research Institutions**: Collect data on farming practices and outcomes

## Future Enhancements

- Token-based grant disbursement
- Multi-signature approvals for large grants
- Integration with IoT sensors for automated yield recording
- Grant milestone payments based on yield targets
- NFT certificates for top-performing farmers

## Contact

For questions or support, please open an issue on the project repository.
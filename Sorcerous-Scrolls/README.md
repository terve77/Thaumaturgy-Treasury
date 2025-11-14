# GrimoireVault: Decentralized Ancient Spell Exchange

## Overview

GrimoireVault is a blockchain-based marketplace smart contract that enables wizards to securely trade mystical spell knowledge. Built on the Stacks blockchain using Clarity, it provides a complete peer-to-peer spell trading platform with built-in escrow protection, reputation tracking, dispute resolution, and automated settlements.

## Features

### Core Functionality
- **Spell Listings**: Wizards can list spells for sale with custom pricing and descriptions
- **Secure Purchases**: Buyers can acquire spells with automatic escrow protection
- **Escrow System**: One-week protection period for buyers after purchase
- **Dispute Resolution**: Built-in conflict management handled by the Archmage Council
- **Reputation System**: Track sales, purchases, ratings, and testimonials
- **Internal Wallet**: Deposit and withdraw STX tokens from contract balance

### Spell Types
The contract supports four categories of ancient spells:
1. **Transmutation Incantation** (Type 1): Ability to transform matter
2. **Divination Ritual** (Type 2): Ability to see future events
3. **Necromancy Curse** (Type 3): Ability to manipulate death
4. **Celestial Blessing** (Type 4): Ability to channel divine power

## Contract Architecture

### Key Constants
- **Tribute Percentage**: 2% platform fee on all transactions
- **Magical Binding Period**: 604,800 seconds (1 week) for buyer protection
- **Archmage Council**: Contract deployer with administrative privileges

### Data Structures

#### Spell Offerings
Stores available spell listings with merchant details, spell type, duration, price, and availability status.

#### Wizard Coin Reserves
Maintains internal STX balances for each wizard within the contract.

#### Mastered Incantations
Records all spells learned by wizards, including purchase details and invocation status.

#### Arcane Practitioner Prestige
Tracks reputation metrics: sales count, purchases count, total rating points, review count, and average rating.

#### Spell Exchange Testimonials
User-generated reviews with ratings and comments for completed transactions.

#### Mystical Binding Reserves
Escrow holdings for active transactions during the protection period.

#### Arcane Conflict Dossiers
Dispute records with testimony, status, and resolution details.

## Public Functions

### Marketplace Operations

#### inscribe-spell-offering
```clarity
(inscribe-spell-offering (spell-classification uint) (potency-duration uint) (tome-price uint) (spell-inscription (string-ascii 256)))
```
List a new spell for sale. Returns the offering index.

**Parameters**:
- spell-classification: Type of spell (1-4)
- potency-duration: Duration in blocks before spell expires
- tome-price: Price in microSTX
- spell-inscription: Description (max 256 characters)

#### learn-spell-with-binding
```clarity
(learn-spell-with-binding (offering-index uint))
```
Purchase a spell with escrow protection. Returns the scroll ID.

**Process**:
1. Validates buyer eligibility and sufficient balance
2. Transfers payment to contract escrow
3. Marks spell as sold
4. Creates mastered spell record
5. Updates reputation for both parties

#### release-mystical-binding
```clarity
(release-mystical-binding (apprentice-principal principal) (scroll-identity uint))
```
Release escrowed funds to merchant. Can be called by buyer or automatically after one week.

#### invoke-mastered-incantation
```clarity
(invoke-mastered-incantation (scroll-identity uint))
```
Activate a learned spell. Can only be invoked once before expiration.

#### withdraw-spell-offering
```clarity
(withdraw-spell-offering (offering-index uint))
```
Remove a spell listing from the marketplace. Merchant only.

### Dispute Management

#### lodge-arcane-conflict
```clarity
(lodge-arcane-conflict (scroll-identity uint) (conflict-testimony (string-ascii 1000)))
```
Create a dispute for a problematic transaction. Must be within escrow period.

#### render-council-judgment
```clarity
(render-council-judgment (docket-number uint) (judgment-outcome uint) (judgment-scrolls (string-ascii 1000)))
```
Administrative function to resolve disputes. Archmage Council only.

**Judgment Outcomes**:
- 1: Awaiting judgment
- 2: Buyer prevails (full refund)
- 3: Seller prevails (full payment)
- 4: Balanced resolution (50/50 split)

### Wallet Management

#### deposit-to-coin-reserve
```clarity
(deposit-to-coin-reserve (deposit-magnitude uint))
```
Add STX to internal contract balance.

#### extract-from-coin-reserve
```clarity
(extract-from-coin-reserve (extraction-magnitude uint))
```
Withdraw STX from internal contract balance.

#### claim-vault-treasury
```clarity
(claim-vault-treasury)
```
Withdraw accumulated platform fees. Archmage Council only.

## Read-Only Functions

### Data Retrieval

- `retrieve-spell-offering`: Get spell listing details
- `inspect-coin-reserve`: Check wizard's internal balance
- `retrieve-mastered-spell`: Get learned spell information
- `inspect-practitioner-prestige`: View wizard's reputation metrics
- `retrieve-testimonial-record`: Get review details
- `inspect-binding-reserve`: Check escrow status
- `retrieve-conflict-dossier`: View dispute information
- `get-vault-metrics`: Get platform statistics

### Utility Functions

- `compute-tribute-allocation`: Calculate platform fee for a transaction
- `authenticate-incantation-class`: Validate spell type
- `calculate-amplified-prestige`: Compute enhanced reputation score
- `verify-master-wizard-status`: Check if wizard qualifies as master (35+ prestige, 5+ sales)
- `get-incantation-designation`: Get human-readable spell type name

## Error Codes

- 100: Unauthorized access
- 101: Resource already exists
- 102: Resource not found
- 103: Insufficient balance
- 104: Invalid amount specified
- 105: Item already sold
- 106: Cannot purchase own listing
- 107: Invalid time duration
- 108: Invalid price amount
- 109: Review already exists
- 110: Cannot review own item
- 111: Invalid rating value
- 112: Dispute already created
- 113: Dispute not found
- 114: Dispute already resolved
- 115: Escrow time expired
- 116: Escrow still active

## Usage Examples

### List a Spell
```clarity
(contract-call? .grimoire-vault inscribe-spell-offering u1 u1000 u5000000 "Ancient transmutation spell - turn lead to gold")
```

### Purchase a Spell
```clarity
;; First deposit funds
(contract-call? .grimoire-vault deposit-to-coin-reserve u5000000)

;; Then purchase
(contract-call? .grimoire-vault learn-spell-with-binding u1)
```

### Invoke a Spell
```clarity
(contract-call? .grimoire-vault invoke-mastered-incantation u1)
```

### File a Dispute
```clarity
(contract-call? .grimoire-vault lodge-arcane-conflict u1 "Spell did not work as described in listing")
```

## Security Features

1. **Escrow Protection**: One-week holding period for all payments
2. **Authorization Checks**: Strict validation of caller permissions
3. **Balance Verification**: Ensures sufficient funds before transactions
4. **Dispute System**: Fair resolution mechanism for problematic trades
5. **Immutable Records**: All transactions permanently recorded on blockchain

## Contract Deployment

The contract deployer automatically becomes the Archmage Council with administrative privileges including:
- Resolving disputes
- Claiming platform fees
- Contract initialization

## Platform Economics

- **Platform Fee**: 2% of all transactions
- **Fee Distribution**: Automatically collected and claimable by Archmage Council
- **Pricing**: Merchants set their own spell prices
- **Refunds**: Available through dispute resolution system

## Development Status

This is a functional smart contract suitable for deployment on Stacks blockchain testnet or mainnet. Thorough testing is recommended before mainnet deployment.
# ProducerIndex

A digital content producer reputation oracle smart contract built on Stacks blockchain using Clarity. The contract measures engagement authenticity, output quality, and audience retention with network effect scoring multipliers to create a comprehensive reputation system for content producers.

## Overview

ProducerIndex provides a decentralized reputation system that tracks and evaluates content producers based on multiple metrics. The system incorporates network effects through producer endorsements, allowing for dynamic reputation scoring that reflects both individual performance and community recognition.

## Features

- **Multi-Dimensional Reputation Tracking**: Measures three core metrics for each producer:
  - Engagement Score: Measures audience interaction and participation
  - Quality Score: Evaluates content production standards
  - Retention Score: Tracks audience retention and loyalty

- **Network Effect Multipliers**: Reputation scores are enhanced through peer endorsements, creating a network effect where well-connected producers gain reputation boosts

- **Content Registry**: Tracks individual content pieces with granular metrics for transparency and accountability

- **Producer Verification**: Contract owner can verify legitimate producers, adding an additional trust layer

- **Dynamic Scoring**: Implements rolling averages that adapt as producers submit new content

- **Global Network Multiplier**: System-wide adjustment mechanism for network growth scaling

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 3
- **Contract Version**: 1.0.0
- **Score Range**: 0-100 for individual metrics
- **Multiplier System**: Basis points (100 = 1.00x)
- **Global Multiplier Range**: 0.50x to 3.00x (50-300 basis points)

## Architecture

### Data Structures

**Producers Map**
```clarity
{
  engagement-score: uint,
  quality-score: uint,
  retention-score: uint,
  total-content: uint,
  active-since: uint,
  last-updated: uint,
  verified: bool
}
```

**Producer Multipliers Map**
```clarity
{
  network-multiplier: uint,
  connection-count: uint,
  reputation-boost: uint
}
```

**Endorsements Map**
```clarity
{
  timestamp: uint,
  weight: uint
}
```

**Content Records Map**
```clarity
{
  quality-score: uint,
  engagement-score: uint,
  retention-score: uint,
  timestamp: uint
}
```

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Stacks CLI](https://docs.stacks.co/docs/stacks-cli) - For deployment and interaction
- Node.js (v14 or higher) - For testing and development tools

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ProducerIndex
```

2. Navigate to the contract directory:
```bash
cd ProducerIndex_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Registering as a Producer

```clarity
(contract-call? .ProducerIndex register-producer)
```

New producers start with default scores of 50 for each metric (engagement, quality, retention) and a base network multiplier of 1.00x.

### Submitting Content

```clarity
(contract-call? .ProducerIndex submit-content u75 u80 u85)
```

Parameters:
- `quality`: Quality score (0-100)
- `engagement`: Engagement score (0-100)
- `retention`: Retention score (0-100)

Returns the content ID for the submitted piece.

### Endorsing Another Producer

```clarity
(contract-call? .ProducerIndex endorse-producer 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 u8)
```

Parameters:
- `producer`: Principal address of the producer to endorse
- `weight`: Endorsement weight (1-10)

### Querying Producer Reputation

```clarity
(contract-call? .ProducerIndex get-reputation-score 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

Returns:
```clarity
{
  base-score: uint,
  network-multiplier: uint,
  final-score: uint,
  verified: bool
}
```

### Getting Producer Profile

```clarity
(contract-call? .ProducerIndex get-producer 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Checking Content Records

```clarity
(contract-call? .ProducerIndex get-content 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 u1)
```

Parameters:
- `producer`: Producer principal address
- `content-id`: Content identifier

## Contract Functions

### Public Functions

#### register-producer
Registers a new producer in the system with default starting metrics.

**Parameters**: None (uses tx-sender)

**Returns**: `(ok true)` on success

**Errors**:
- `err-already-exists (u102)`: Producer already registered

#### submit-content
Records a new content submission with quality metrics.

**Parameters**:
- `quality` (uint): Quality score (0-100)
- `engagement` (uint): Engagement score (0-100)
- `retention` (uint): Retention score (0-100)

**Returns**: `(ok content-id)` with the new content ID

**Errors**:
- `err-not-found (u101)`: Producer not registered
- `err-invalid-score (u103)`: Score outside valid range

#### endorse-producer
Creates an endorsement relationship that boosts the target producer's network multiplier.

**Parameters**:
- `producer` (principal): Producer to endorse
- `weight` (uint): Endorsement weight (1-10)

**Returns**: `(ok true)` on success

**Errors**:
- `err-not-found (u101)`: Endorser or producer not registered
- `err-unauthorized (u104)`: Cannot self-endorse
- `err-invalid-score (u103)`: Invalid weight value

#### verify-producer
Marks a producer as verified (owner only).

**Parameters**:
- `producer` (principal): Producer to verify

**Returns**: `(ok true)` on success

**Errors**:
- `err-owner-only (u100)`: Caller is not contract owner
- `err-not-found (u101)`: Producer not registered

#### update-global-multiplier
Adjusts the global network multiplier (owner only).

**Parameters**:
- `new-multiplier` (uint): New multiplier value (50-300 basis points)

**Returns**: `(ok true)` on success

**Errors**:
- `err-owner-only (u100)`: Caller is not contract owner
- `err-invalid-multiplier (u105)`: Multiplier outside valid range

### Read-Only Functions

#### get-producer
Retrieves complete producer profile data.

**Parameters**:
- `producer` (principal): Producer address

**Returns**: Producer profile object or error

#### get-producer-multipliers
Retrieves producer's network effect multipliers.

**Parameters**:
- `producer` (principal): Producer address

**Returns**: Multiplier data object or error

#### get-reputation-score
Calculates composite reputation score with all multipliers applied.

**Parameters**:
- `producer` (principal): Producer address

**Returns**: Reputation score breakdown object

#### get-content
Retrieves specific content record metrics.

**Parameters**:
- `producer` (principal): Producer address
- `content-id` (uint): Content identifier

**Returns**: Content metrics object or error

#### get-endorsement
Checks endorsement status between two producers.

**Parameters**:
- `endorser` (principal): Endorser address
- `producer` (principal): Producer address

**Returns**: Endorsement data or none

#### get-total-producers
Returns total number of registered producers.

**Returns**: `(ok uint)` with producer count

#### get-global-multiplier
Returns current global network multiplier.

**Returns**: `(ok uint)` with multiplier value

#### is-verified
Checks if a producer is verified.

**Parameters**:
- `producer` (principal): Producer address

**Returns**: `(ok bool)` verification status

#### get-content-count
Returns total content count for a producer.

**Parameters**:
- `producer` (principal): Producer address

**Returns**: `(ok uint)` with content count

## Deployment Guide

### Testnet Deployment

1. Configure your testnet account in Clarinet:
```bash
clarinet deployments generate --testnet
```

2. Update deployment configuration:
Edit `ProducerIndex_contract/settings/Testnet.toml` with your deployment parameters.

3. Deploy to testnet:
```bash
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Generate mainnet deployment plan:
```bash
clarinet deployments generate --mainnet
```

2. Configure mainnet settings:
Edit `ProducerIndex_contract/settings/Mainnet.toml` with production parameters.

3. Review deployment plan carefully:
```bash
cat deployments/mainnet.yaml
```

4. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

### Post-Deployment Verification

After deployment, verify the contract is functioning correctly:

```bash
# Check contract is deployed
clarinet console
```

In the console:
```clarity
(contract-call? .ProducerIndex get-total-producers)
(contract-call? .ProducerIndex get-global-multiplier)
```

## Reputation Scoring Algorithm

The reputation system uses a multi-layered scoring approach:

### Base Score Calculation
```
base_score = (engagement_score + quality_score + retention_score) / 3
```

### Network Multiplier Application
```
multiplied_score = (base_score * network_multiplier) / 100
```

The network multiplier increases with endorsements:
```
network_multiplier = 100 + (reputation_boost / 10)
reputation_boost = sum of all endorsement weights
```

### Global Adjustment
```
final_score = (multiplied_score * global_network_multiplier) / 100
```

### Example Calculation

For a producer with:
- Engagement: 75
- Quality: 80
- Retention: 85
- Network multiplier: 120 (1.20x from endorsements)
- Global multiplier: 100 (1.00x)

```
base_score = (75 + 80 + 85) / 3 = 80
multiplied_score = (80 * 120) / 100 = 96
final_score = (96 * 100) / 100 = 96
```

## Security Considerations

### Access Control
- Only the contract owner can verify producers
- Only the contract owner can update the global multiplier
- Producers cannot endorse themselves
- All score inputs are validated against defined ranges

### Data Integrity
- All scores must be within 0-100 range
- Endorsement weights limited to 1-10
- Global multiplier restricted to 0.50x-3.00x range
- Duplicate producer registrations prevented

### Best Practices

1. **Producer Registration**: Ensure producers register before submitting content or receiving endorsements

2. **Score Validation**: Always validate input scores are within acceptable ranges before submission

3. **Endorsement Strategy**: Consider endorsement weights carefully as they permanently affect network multipliers

4. **Owner Key Management**: Protect the contract owner private key as it controls verification and global parameters

5. **Content Submission**: Submit content regularly to maintain accurate rolling averages

6. **Monitoring**: Track producer metrics over time to identify anomalies or gaming attempts

### Known Limitations

- Rolling average implementation uses simple mean (consider weighted average for production)
- No mechanism to revoke endorsements once given
- Network multiplier can only increase, never decrease
- No rate limiting on content submissions
- Score updates use integer division (potential precision loss)

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-not-found | Producer or content not found |
| u102 | err-already-exists | Producer already registered |
| u103 | err-invalid-score | Score value outside valid range |
| u104 | err-unauthorized | Unauthorized operation (e.g., self-endorsement) |
| u105 | err-invalid-multiplier | Multiplier value outside valid range |

## Development

### Project Structure
```
ProducerIndex/
├── README.md
└── ProducerIndex_contract/
    ├── Clarinet.toml
    ├── contracts/
    │   └── ProducerIndex.clar
    ├── settings/
    │   ├── Devnet.toml
    │   ├── Testnet.toml
    │   └── Mainnet.toml
    ├── tests/
    ├── package.json
    └── tsconfig.json
```

### Testing

Create comprehensive tests for all contract functions:

```bash
# Run all tests
clarinet test

# Run with coverage
clarinet test --coverage

# Run specific test file
clarinet test tests/ProducerIndex_test.ts
```

### Local Development

Start local development environment:

```bash
# Start Clarinet console
clarinet console

# Deploy contracts locally
clarinet integrate

# Check contract analysis
clarinet check --enable-analysis
```

## Contributing

When contributing to this project:

1. Ensure all tests pass
2. Follow Clarity best practices
3. Update documentation for new features
4. Add appropriate error handling
5. Consider gas optimization
6. Validate all inputs

## License

This project is provided as-is for educational and development purposes.

## Resources

- [Clarity Language Reference](https://docs.stacks.co/clarity)
- [Stacks Blockchain Documentation](https://docs.stacks.co)
- [Clarinet Documentation](https://github.com/hirosystems/clarinet)
- [Hiro Platform](https://www.hiro.so)

## Support

For questions, issues, or contributions, please refer to the project repository issue tracker.

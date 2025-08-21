# Astralis Protocol

**Multi-Layered Yield & Governance Engine on Stacks**

[![Stacks](https://img.shields.io/badge/Stacks-Blockchain-purple)](https://stacks.org)
[![Clarity](https://img.shields.io/badge/Smart_Contract-Clarity-blue)](https://clarity-lang.org)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

## 🌟 Vision

Astralis pioneers a new era of decentralized wealth management by fusing adaptive staking incentives, transparent governance, and security-first architecture into a unified protocol. With Bitcoin-level settlement guarantees via Stacks, Astralis empowers capital efficiency while ensuring sustainability, fairness, and security.

## 🎯 Core Value Proposition

- **Progressive Staking Tiers**: Designed for both retail and institutional participants with tiered reward structures
- **Intelligent Lock Multipliers**: Reward long-term conviction with enhanced yield opportunities  
- **Robust Governance Framework**: On-chain community-led policy evolution and decision making
- **Multi-Dimensional Risk Management**: Cooldown withdrawals and emergency suspension controls
- **Bitcoin Security**: Leveraging Stacks' unique Bitcoin settlement guarantees

## 🏗️ Protocol Architecture

### Staking Tiers

| Tier | Name | Minimum Stake | Reward Multiplier | Features |
|------|------|---------------|-------------------|----------|
| 1 | Foundation | 1 STX | 1.00x | Basic staking |
| 2 | Growth | 5 STX | 1.50x | Enhanced rewards + governance participation |
| 3 | Zenith | 10 STX | 2.00x | Maximum rewards + full feature access |

### Lock-up Periods & Multipliers

- **No Lock**: 1.00x multiplier
- **30 Days (4,320 blocks)**: 1.25x multiplier  
- **60 Days (8,640 blocks)**: 1.50x multiplier

### Economic Parameters

- **Base APY**: 5% annual percentage yield
- **Minimum Stake**: 1 STX (1,000,000 µSTX)
- **Cooldown Period**: 24 hours (1,440 blocks)
- **Governance Threshold**: 1 STX voting power minimum

## 🔧 Technical Features

### Smart Contract Components

#### Core Functionality

- **STX Staking**: Deposit STX tokens with optional lock-up periods
- **Reward Calculation**: Automated yield generation based on stake amount, tier, and lock multiplier
- **Cooldown System**: Secure two-step withdrawal process
- **Emergency Controls**: Circuit breakers and pause functionality

#### Governance System

- **Proposal Creation**: Community-driven governance proposals
- **Weighted Voting**: Vote power proportional to staking position
- **Execution Framework**: On-chain proposal execution after successful votes

#### Security Features

- **Multi-sig Compatible**: Contract owner controls for critical functions
- **Pauseable**: Emergency pause mechanism for protocol protection
- **Input Validation**: Comprehensive parameter and state validation
- **Overflow Protection**: Safe arithmetic operations throughout

## 🚀 Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks smart contract development environment
- [Node.js](https://nodejs.org/) v16+ for testing framework
- [Stacks CLI](https://docs.stacks.co/build-apps/references/stacks-cli) for deployment

### Installation

1. **Clone the repository**

   ```bash
   git clone https://github.com/timothy-sam/astralis.git
   cd astralis
   ```

2. **Install dependencies**

   ```bash
   npm install
   ```

3. **Verify installation**

   ```bash
   clarinet check
   ```

### Development Workflow

#### Contract Validation

```bash
# Check contract syntax and types
clarinet check

# Run comprehensive test suite
npm test

# Format contracts
clarinet fmt
```

#### Local Testing

```bash
# Start local devnet
clarinet integrate

# Deploy to local testnet
clarinet deploy --devnet
```

#### Interactive Console

```bash
# Launch Clarinet console
clarinet console

# Example interactions
(contract-call? .astralis stake-stx u5000000 u0)
(contract-call? .astralis get-stx-pool)
```

## 📋 Usage Examples

### Basic Staking Operations

#### Stake STX (No Lock)

```clarity
;; Stake 5 STX without lock-up
(contract-call? .astralis stake-stx u5000000 u0)
```

#### Stake STX with Lock-up

```clarity
;; Stake 10 STX for 60 days (maximum multiplier)
(contract-call? .astralis stake-stx u10000000 u8640)
```

#### Initiate Withdrawal

```clarity
;; Start cooldown period for unstaking
(contract-call? .astralis initiate-unstake u5000000)

;; Complete withdrawal after cooldown
(contract-call? .astralis complete-unstake)
```

### Governance Participation

#### Create Proposal

```clarity
;; Submit governance proposal (requires 1+ STX voting power)
(contract-call? .astralis create-proposal 
  u"Increase base reward rate to 6%" 
  u2880) ;; 48 hour voting period
```

#### Vote on Proposal

```clarity
;; Vote in favor of proposal #1
(contract-call? .astralis vote-on-proposal u1 true)

;; Vote against proposal #1  
(contract-call? .astralis vote-on-proposal u1 false)
```

### Read-Only Queries

```clarity
;; Get total STX in protocol
(contract-call? .astralis get-stx-pool)

;; Get total proposals
(contract-call? .astralis get-proposal-count)

;; Get contract owner
(contract-call? .astralis get-contract-owner)
```

## 🧪 Testing

The protocol includes comprehensive test coverage across all major functionality:

```bash
# Run full test suite
npm test

# Run specific test file
npm test -- astralis.test.ts

# Test with coverage reporting
npm run test:coverage
```

### Test Categories

- **Unit Tests**: Individual function validation
- **Integration Tests**: Multi-step workflow testing  
- **Edge Cases**: Boundary condition and error handling
- **Security Tests**: Access control and validation checks

## 📊 Contract State & Data Structures

### State Variables

- `contract-paused`: Emergency pause state
- `emergency-mode`: Critical security mode
- `stx-pool`: Total STX locked in protocol
- `base-reward-rate`: Current APY (basis points)
- `minimum-stake`: Minimum participation threshold
- `cooldown-period`: Withdrawal delay (blocks)
- `proposal-count`: Total governance proposals

### Data Maps

- `UserPositions`: User portfolio and tier information
- `StakingPositions`: Active stake tracking and rewards
- `TierLevels`: Tier configuration and multipliers
- `Proposals`: Governance proposal registry

## 🔐 Security Considerations

### Access Controls

- **Contract Owner**: Emergency functions and parameter updates
- **Stake Holders**: Governance participation based on voting power
- **Time Locks**: Cooldown periods prevent immediate withdrawals

### Risk Mitigation

- **Input Validation**: All parameters validated before execution
- **Overflow Protection**: Safe arithmetic prevents integer overflow
- **Emergency Pause**: Circuit breaker for critical situations
- **Cooldown System**: Prevents flash loan and MEV attacks

### Audit Recommendations

- [ ] External security audit before mainnet deployment
- [ ] Formal verification of critical functions
- [ ] Economic modeling and stress testing
- [ ] Multi-sig implementation for contract owner functions

## 🛣️ Roadmap

### Phase 1: Core Protocol ✅

- [x] Basic staking and unstaking
- [x] Tier-based reward system
- [x] Lock-up multipliers
- [x] Governance framework

### Phase 2: Advanced Features 🚧

- [ ] Automated reward distribution
- [ ] Proposal execution framework  
- [ ] Advanced governance features
- [ ] Integration APIs

### Phase 3: Ecosystem Expansion 📋

- [ ] Cross-protocol integrations
- [ ] Mobile wallet support
- [ ] Analytics dashboard
- [ ] Institutional features

## 🤝 Contributing

We welcome contributions from the Stacks community! Please see our [Contributing Guidelines](CONTRIBUTING.md) for details on:

- Code standards and formatting
- Test requirements
- Pull request process
- Issue reporting

### Development Setup

1. Fork the repository
2. Create feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open Pull Request

## 📜 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🔗 Links & Resources

- **Stacks Explorer**: [explorer.stacks.co](https://explorer.stacks.co)
- **Clarity Language**: [clarity-lang.org](https://clarity-lang.org)
- **Stacks Blockchain**: [stacks.org](https://stacks.org)

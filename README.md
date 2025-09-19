# Supply Chain Authenticity Verification System

A comprehensive blockchain-based supply chain management platform built on the Stacks blockchain that provides real-time tracking of product authenticity across distributed manufacturing and distribution networks.

## Features

### Core Capabilities
- **Distributed Product Tracking**: Manage products across global supply chain networks
- **Real-time Authenticity Verification**: Advanced algorithms for counterfeit detection
- **Automated Compliance Monitoring**: Continuous monitoring with automated penalty assessment
- **Transparent Audit Trails**: Complete regulatory compliance documentation
- **Multi-stakeholder Access Control**: Role-based authorization system
- **Financial Penalty Management**: Automated penalty collection and treasury management

### Key Benefits
- **Brand Protection**: Safeguard against counterfeit products
- **Consumer Trust**: Verifiable product authenticity
- **Regulatory Compliance**: Automated audit trails and reporting
- **Cost Reduction**: Reduced manual verification processes
- **Supply Chain Transparency**: End-to-end product visibility

## System Architecture

### Smart Contract Components

#### Product Registry
- Manufacturer registration and management
- Product authenticity baseline establishment
- Real-time verification score tracking
- Activity status monitoring

#### Verification System
- Authenticity score analysis
- Deviation detection algorithms
- Risk level assessment (normal, minor, moderate, severe)
- Automated investigation triggering

#### Investigation Management
- Automated case creation for suspicious products
- Penalty calculation based on severity
- Case resolution and payment processing
- Historical case tracking

#### Access Control
- Administrator privileges for system management
- Authorized auditor access for verification
- Manufacturer ownership verification
- Multi-role permission system

## Getting Started

### Prerequisites
- Stacks blockchain development environment
- Clarinet CLI tool for testing and deployment
- STX tokens for transaction fees and penalties

### Installation

1. Clone the repository:
```bash
git clone https://github.com/nonso162/supply-chain-verification
cd supply-chain-verification
```

2. Initialize the Clarinet project:
```bash
clarinet new supply-chain-verification
cd supply-chain-verification
```

3. Deploy the smart contract:
```bash
clarinet contract deploy supply-chain-verification
```

### Quick Start

#### 1. Authorize Auditors
```clarity
(contract-call? .supply-chain-verification authorize-auditor 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

#### 2. Register Products
```clarity
(contract-call? .supply-chain-verification register-product 
  'SP1HTBVD3JG9C05J7HBJTHGR0GGW7KXW28M5JS8QE 
  "Premium Coffee Beans - Ethiopian Blend")
```

#### 3. Verify Product Authenticity
```clarity
(contract-call? .supply-chain-verification verify-product-authenticity u1 u95)
```

## Usage Examples

### Product Registration
Register new products in the supply chain network:
```clarity
;; Register a new product
(contract-call? .supply-chain-verification register-product 
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 
  "Organic Tea Leaves - Earl Grey")
```

### Authenticity Verification
Verify product authenticity and trigger investigations:
```clarity
;; Verify product with high authenticity score (normal)
(contract-call? .supply-chain-verification verify-product-authenticity u1 u100)

;; Verify product with suspicious score (triggers investigation)
(contract-call? .supply-chain-verification verify-product-authenticity u1 u350)
```

### Investigation Resolution
Resolve counterfeit investigations and collect penalties:
```clarity
;; Resolve investigation case and pay penalty
(contract-call? .supply-chain-verification resolve-investigation u1)
```

## Data Queries

### Product Information
```clarity
;; Get complete product details
(contract-call? .supply-chain-verification get-product-info u1)

;; Get verification history
(contract-call? .supply-chain-verification get-verification-record u1 u1)

;; Check authenticity deviation
(contract-call? .supply-chain-verification get-authenticity-deviation u1)
```

### System Statistics
```clarity
;; Get overall system statistics
(contract-call? .supply-chain-verification get-system-stats)

;; Check manufacturer portfolio
(contract-call? .supply-chain-verification get-manufacturer-product-count 
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## Configuration

### Risk Assessment Thresholds
- **Low Risk**: 150% of baseline (50% above normal)
- **Medium Risk**: 200% of baseline (100% above normal)
- **High Risk**: 300% of baseline (200% above normal)

### Penalty Structure
- **Minor Violations**: 1 STX
- **Moderate Violations**: 5 STX
- **Severe Violations**: 10 STX

### System Limits
- Maximum products: 999,999
- Maximum investigation cases: 999,999
- Product description limit: 100 characters

## Security Features

### Access Control
- **Administrator**: Full system control and treasury management
- **Authorized Auditors**: Product verification and investigation access
- **Manufacturers**: Product ownership and deactivation rights

### Input Validation
- Principal address validation
- Product ID range checking
- Authenticity score validation
- Description format verification

### Financial Security
- Protected treasury management
- Secure penalty collection
- Balance verification for withdrawals

## Testing

Run the test suite:
```bash
clarinet test
```

Test specific functions:
```bash
clarinet console
# Test product registration
(contract-call? .supply-chain-verification register-product tx-sender "Test Product")
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Open a Pull Request

## Support

For support and questions:
- Create an issue in the GitHub repository
- Contact the development team
- Check the documentation for detailed guides

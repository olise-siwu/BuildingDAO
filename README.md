# BuildingDAO

Multi-tenant governance framework for residential complex coordination on the Stacks blockchain.

## Overview

BuildingDAO is a decentralized autonomous organization (DAO) smart contract designed to facilitate democratic governance and financial management for residential buildings and complexes. Built on the Stacks blockchain using Clarity, it enables transparent tenant coordination, proposal-based decision making, and maintenance fee collection.

## Features

### Tenant Management
- Register and manage multiple residential units
- Add and remove tenants from specific units
- Track unit occupancy and square footage
- Maintain active tenant registry with join dates and payment history

### Democratic Governance
- Proposal creation system for building decisions
- One-tenant-one-vote mechanism
- Configurable voting periods (default: ~10 days)
- Quorum requirements (default: 50% participation)
- Approval thresholds (default: 66% majority)
- Automatic proposal execution after voting period

### Financial Management
- Maintenance fee collection in STX
- Transparent contribution tracking per tenant
- Secure fund custody within contract
- Configurable fee amounts per unit

### Administrative Controls
- Owner-only administrative functions
- Dynamic governance parameter updates
- Unit registration and tenant assignment
- Voting parameter configuration

## Technical Specifications

### Blockchain
- **Platform**: Stacks Blockchain
- **Language**: Clarity
- **Version**: 3
- **Epoch**: Latest

### Contract Architecture

#### Data Variables
- `proposal-count`: Total number of proposals created
- `total-units`: Number of registered units in the building
- `voting-period`: Duration of voting in blocks (default: 1440 blocks)
- `quorum-percentage`: Minimum participation required (default: 50%)
- `approval-threshold`: Percentage of yes votes needed (default: 66%)
- `maintenance-fee-per-unit`: Fee amount in microSTX (default: 1,000,000 microSTX = 1 STX)

#### Data Maps
- **tenants**: Maps principal addresses to tenant information (unit number, join date, active status, fees paid)
- **units**: Maps unit numbers to unit details (owner, occupancy status, square footage)
- **proposals**: Maps proposal IDs to proposal details (proposer, title, description, voting data, execution status)
- **proposal-votes**: Tracks individual votes per proposal
- **maintenance-contributions**: Records total maintenance fees paid by each tenant

#### Error Codes
- `u100`: Owner-only operation
- `u101`: Not a registered tenant
- `u102`: Already a tenant
- `u103`: Unit already occupied
- `u104`: Invalid proposal
- `u105`: Already voted on proposal
- `u106`: Proposal voting period expired
- `u107`: Proposal still active
- `u108`: Insufficient votes (quorum not met)
- `u109`: Invalid unit number
- `u110`: Insufficient balance

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) (v2.0 or higher)
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Stacks CLI](https://docs.stacks.co/write-smart-contracts/cli) (optional)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd BuildingDAO
```

2. Install dependencies:
```bash
cd BuildingDAO_contract
npm install
```

3. Verify contract integrity:
```bash
clarinet check
```

4. Run tests:
```bash
clarinet test
```

## Usage Examples

### Deploying the Contract

```bash
# Deploy to testnet
clarinet deployments generate --testnet
clarinet deployments apply --testnet

# Deploy to mainnet
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

### Interacting with the Contract

#### Register a Unit (Owner Only)
```clarity
(contract-call? .BuildingDAO register-unit u101 u850)
;; Registers unit 101 with 850 square feet
;; Returns: (ok u101)
```

#### Add a Tenant (Owner Only)
```clarity
(contract-call? .BuildingDAO add-tenant 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u101)
;; Assigns tenant to unit 101
;; Returns: (ok true)
```

#### Create a Proposal (Tenant)
```clarity
(contract-call? .BuildingDAO create-proposal
    "Roof Repair Proposal"
    "Proposal to repair the building roof. Estimated cost: 50 STX. Timeline: 2 months."
    "maintenance")
;; Returns: (ok u1) where u1 is the proposal ID
```

#### Vote on a Proposal (Tenant)
```clarity
(contract-call? .BuildingDAO vote-on-proposal u1 true)
;; Vote 'true' for yes, 'false' for no
;; Returns: (ok true)
```

#### Execute a Proposal (Anyone, after voting period)
```clarity
(contract-call? .BuildingDAO execute-proposal u1)
;; Returns: (ok true) if approved, (ok false) if rejected
```

#### Pay Maintenance Fee (Tenant)
```clarity
(contract-call? .BuildingDAO pay-maintenance-fee)
;; Transfers maintenance fee to contract
;; Returns: (ok true)
```

### Read-Only Functions

#### Get Tenant Information
```clarity
(contract-call? .BuildingDAO get-tenant-info 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### Get Proposal Details
```clarity
(contract-call? .BuildingDAO get-proposal u1)
```

#### Get Proposal Results
```clarity
(contract-call? .BuildingDAO get-proposal-results u1)
```

#### Get Voting Parameters
```clarity
(contract-call? .BuildingDAO get-voting-parameters)
```

#### Check if Address is Tenant
```clarity
(contract-call? .BuildingDAO is-tenant 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### Get Contract Balance
```clarity
(contract-call? .BuildingDAO get-contract-balance)
```

## Contract Functions Documentation

### Public Functions

#### Administrative Functions (Owner Only)

**register-unit**
```clarity
(define-public (register-unit (unit-number uint) (square-footage uint)))
```
Registers a new unit in the building system. Only callable by contract owner.
- Parameters:
  - `unit-number`: Unique identifier for the unit
  - `square-footage`: Size of the unit in square feet
- Returns: `(ok unit-number)` on success
- Errors: `err-owner-only`, `err-unit-occupied`

**add-tenant**
```clarity
(define-public (add-tenant (tenant principal) (unit-number uint)))
```
Assigns a tenant to a registered unit. Only callable by contract owner.
- Parameters:
  - `tenant`: Principal address of the tenant
  - `unit-number`: Unit to assign tenant to
- Returns: `(ok true)` on success
- Errors: `err-owner-only`, `err-already-tenant`, `err-unit-occupied`, `err-invalid-unit`

**remove-tenant**
```clarity
(define-public (remove-tenant (tenant principal)))
```
Removes a tenant from the building and frees their unit. Only callable by contract owner.
- Parameters:
  - `tenant`: Principal address of the tenant to remove
- Returns: `(ok true)` on success
- Errors: `err-owner-only`, `err-not-tenant`, `err-invalid-unit`

**update-voting-period**
```clarity
(define-public (update-voting-period (new-period uint)))
```
Updates the voting period duration in blocks. Only callable by contract owner.

**update-quorum-percentage**
```clarity
(define-public (update-quorum-percentage (new-quorum uint)))
```
Updates the minimum quorum requirement (0-100). Only callable by contract owner.

**update-approval-threshold**
```clarity
(define-public (update-approval-threshold (new-threshold uint)))
```
Updates the approval threshold percentage (0-100). Only callable by contract owner.

**update-maintenance-fee**
```clarity
(define-public (update-maintenance-fee (new-fee uint)))
```
Updates the maintenance fee amount in microSTX. Only callable by contract owner.

#### Tenant Functions

**create-proposal**
```clarity
(define-public (create-proposal (title (string-ascii 100)) (description (string-ascii 500)) (proposal-type (string-ascii 50))))
```
Creates a new governance proposal. Only callable by active tenants.
- Parameters:
  - `title`: Brief proposal title (max 100 characters)
  - `description`: Detailed proposal description (max 500 characters)
  - `proposal-type`: Category of proposal (e.g., "maintenance", "policy", "budget")
- Returns: `(ok proposal-id)` with new proposal ID
- Errors: `err-not-tenant`

**vote-on-proposal**
```clarity
(define-public (vote-on-proposal (proposal-id uint) (vote-yes bool)))
```
Casts a vote on an active proposal. Only callable by active tenants, once per proposal.
- Parameters:
  - `proposal-id`: ID of the proposal to vote on
  - `vote-yes`: true for yes, false for no
- Returns: `(ok true)` on success
- Errors: `err-not-tenant`, `err-invalid-proposal`, `err-already-voted`, `err-proposal-expired`

**execute-proposal**
```clarity
(define-public (execute-proposal (proposal-id uint)))
```
Executes a proposal after voting period ends. Callable by anyone.
- Parameters:
  - `proposal-id`: ID of the proposal to execute
- Returns: `(ok true)` if approved, `(ok false)` if rejected
- Errors: `err-invalid-proposal`, `err-proposal-active`, `err-insufficient-votes`

**pay-maintenance-fee**
```clarity
(define-public (pay-maintenance-fee))
```
Allows tenants to pay their maintenance fees. Transfers STX to contract.
- Returns: `(ok true)` on success
- Errors: `err-not-tenant`, transfer errors

### Read-Only Functions

**get-tenant-info**
```clarity
(define-read-only (get-tenant-info (tenant principal)))
```
Returns tenant information including unit number, join date, active status, and fees paid.

**get-unit-info**
```clarity
(define-read-only (get-unit-info (unit-number uint)))
```
Returns unit information including owner, occupancy status, and square footage.

**get-proposal**
```clarity
(define-read-only (get-proposal (proposal-id uint)))
```
Returns complete proposal details including proposer, description, vote counts, and execution status.

**get-vote**
```clarity
(define-read-only (get-vote (proposal-id uint) (voter principal)))
```
Returns how a specific tenant voted on a proposal.

**get-maintenance-contribution**
```clarity
(define-read-only (get-maintenance-contribution (tenant principal)))
```
Returns total maintenance fees contributed by a tenant.

**get-total-units**
```clarity
(define-read-only (get-total-units))
```
Returns the total number of registered units.

**get-proposal-count**
```clarity
(define-read-only (get-proposal-count))
```
Returns the total number of proposals created.

**get-voting-parameters**
```clarity
(define-read-only (get-voting-parameters))
```
Returns current governance parameters (voting period, quorum, threshold, maintenance fee).

**get-contract-balance**
```clarity
(define-read-only (get-contract-balance))
```
Returns the total STX balance held by the contract.

**is-tenant**
```clarity
(define-read-only (is-tenant (address principal)))
```
Checks if an address is an active tenant.

**get-proposal-results**
```clarity
(define-read-only (get-proposal-results (proposal-id uint)))
```
Returns voting results and status for a proposal.

## Deployment Guide

### Development Deployment (Clarinet Console)

1. Start the Clarinet console:
```bash
cd BuildingDAO_contract
clarinet console
```

2. Deploy and interact:
```clarity
;; Deploy is automatic in console
;; Register units
(contract-call? .BuildingDAO register-unit u101 u850)
(contract-call? .BuildingDAO register-unit u102 u900)

;; Add tenants
(contract-call? .BuildingDAO add-tenant 'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5 u101)
```

### Testnet Deployment

1. Configure deployment in `deployments/default.testnet-plan.yaml`

2. Generate deployment plan:
```bash
clarinet deployments generate --testnet
```

3. Apply deployment:
```bash
clarinet deployments apply --testnet
```

4. Note the deployed contract address for frontend integration

### Mainnet Deployment

1. Audit the contract thoroughly
2. Complete security review
3. Test all functions on testnet extensively
4. Generate mainnet deployment:
```bash
clarinet deployments generate --mainnet
```

5. Review deployment plan carefully
6. Apply deployment:
```bash
clarinet deployments apply --mainnet
```

7. Verify contract on explorer

### Post-Deployment Steps

1. Register all building units using `register-unit`
2. Configure governance parameters if needed
3. Add tenants to their respective units
4. Document contract address for tenant access
5. Set up frontend or CLI tool for tenant interaction

## Security Notes

### Access Control
- **Owner Privileges**: The contract owner (deployer) has exclusive rights to:
  - Register and manage units
  - Add and remove tenants
  - Update governance parameters
  - The owner address is immutably set at deployment via `tx-sender`

### Best Practices
- **Proposal Validation**: All proposals must come from active tenants
- **Vote Integrity**: Each tenant can only vote once per proposal
- **Double-Spending Prevention**: STX transfers use Clarity's built-in `stx-transfer?`
- **State Consistency**: Unit occupancy and tenant status are synchronized

### Known Limitations
- **No Emergency Stop**: Contract has no pause mechanism
- **Fixed Vote Weight**: All tenants have equal voting power (1 vote each)
- **Owner Dependency**: Critical operations require owner intervention
- **No Fund Withdrawal**: Contract does not implement maintenance fund distribution (requires additional implementation)

### Recommendations
1. **Multi-Signature Owner**: Consider using a multi-sig wallet as contract owner
2. **Proposal Categories**: Establish clear governance for different proposal types
3. **Fee Management**: Implement additional functions for fund allocation and contractor payments
4. **Audit**: Conduct a professional security audit before mainnet deployment
5. **Testing**: Thoroughly test all edge cases, especially proposal execution logic
6. **Documentation**: Maintain clear records of all governance decisions
7. **Upgrade Path**: Plan for contract upgrades or migration strategies

### Governance Considerations
- Quorum and approval thresholds should be set based on building size and tenant engagement
- Voting periods should account for block time variations (~10 minutes on Stacks)
- Consider implementing weighted voting based on unit size or ownership percentage for future versions
- Establish off-chain processes for proposal discussion before on-chain voting

## Contributing

Contributions are welcome. Please follow these guidelines:
1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with detailed description

## License

This project is provided as-is for educational and governance purposes. Review and customize according to your specific requirements and legal jurisdiction.

## Support

For questions, issues, or feature requests, please open an issue in the repository.

## Acknowledgments

Built with Clarity for the Stacks blockchain ecosystem.

# BuildingDAO Smart Contract

## Overview
A comprehensive multi-tenant governance framework for residential complex coordination built on the Stacks blockchain using Clarity.

## Features

### 1. **Unit Management**
- Register units with unique numbers and square footage
- Track unit occupancy status
- Associate tenants with specific units

### 2. **Tenant Management**
- Add tenants to units (owner only)
- Remove tenants from units (owner only)
- Track tenant join dates and activity status
- Monitor maintenance fee payments per tenant

### 3. **Governance System**
- **Proposal Creation**: Any active tenant can create proposals
- **Voting Mechanism**: One vote per tenant (can be extended based on unit size)
- **Voting Period**: Configurable (default: ~10 days)
- **Quorum Requirement**: Configurable (default: 50%)
- **Approval Threshold**: Configurable (default: 66%)
- **Proposal Execution**: Automatic approval/rejection after voting period

### 4. **Maintenance Fee Management**
- Tenants can pay maintenance fees in STX
- Track individual contributions
- Contract holds maintenance fund

### 5. **Governance Parameters** (Owner Configurable)
- Voting period duration
- Quorum percentage
- Approval threshold
- Maintenance fee amount

## Key Functions

### Public Functions

#### Unit & Tenant Management
- `register-unit(unit-number, square-footage)` - Register a new unit
- `add-tenant(tenant, unit-number)` - Add tenant to unit
- `remove-tenant(tenant)` - Remove tenant from building

#### Governance
- `create-proposal(title, description, proposal-type)` - Create governance proposal
- `vote-on-proposal(proposal-id, vote-yes)` - Vote on active proposal
- `execute-proposal(proposal-id)` - Execute proposal after voting ends

#### Finance
- `pay-maintenance-fee()` - Pay maintenance fees to contract

#### Configuration (Owner Only)
- `update-voting-period(new-period)`
- `update-quorum-percentage(new-quorum)`
- `update-approval-threshold(new-threshold)`
- `update-maintenance-fee(new-fee)`

### Read-Only Functions
- `get-tenant-info(tenant)` - Get tenant details
- `get-unit-info(unit-number)` - Get unit details
- `get-proposal(proposal-id)` - Get proposal details
- `get-vote(proposal-id, voter)` - Get specific vote
- `get-maintenance-contribution(tenant)` - Get tenant's contributions
- `get-total-units()` - Get total registered units
- `get-proposal-count()` - Get total proposals
- `get-voting-parameters()` - Get current governance parameters
- `get-contract-balance()` - Get STX balance in contract
- `is-tenant(address)` - Check if address is active tenant
- `get-proposal-results(proposal-id)` - Get proposal voting results

## Error Codes
- `u100` - Owner only operation
- `u101` - Not a tenant
- `u102` - Already a tenant
- `u103` - Unit already occupied
- `u104` - Invalid proposal
- `u105` - Already voted
- `u106` - Proposal expired
- `u107` - Proposal still active
- `u108` - Insufficient votes (quorum not met)
- `u109` - Invalid unit
- `u110` - Insufficient balance

## Compilation Status
✅ Contract compiles successfully with Clarinet
⚠️ 10 warnings (expected - related to unchecked data, safe in this context)

## Usage Example Flow

1. **Setup**: Owner registers units using `register-unit`
2. **Onboarding**: Owner adds tenants using `add-tenant`
3. **Governance**: Tenants create proposals using `create-proposal`
4. **Voting**: Tenants vote using `vote-on-proposal`
5. **Execution**: Anyone can execute after voting period using `execute-proposal`
6. **Maintenance**: Tenants pay fees using `pay-maintenance-fee`

## Security Features
- Owner-only administrative functions
- Active tenant validation for proposals and voting
- No double voting enforcement
- Voting period enforcement
- Quorum and approval threshold validation

## Future Enhancements (Possible)
- Weighted voting based on unit square footage
- Emergency proposals with shorter voting periods
- Budget allocation from maintenance fund
- Multi-signature owner controls
- Delegate voting mechanism

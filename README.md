# GrantDAO

A decentralized autonomous organization (DAO) for research funding allocation with community-driven project prioritization built on the Stacks blockchain using Clarity smart contracts.

## Overview

GrantDAO is a transparent and democratic grant management system that enables DAO members to propose research projects, vote on funding priorities, and allocate treasury resources based on community consensus. The protocol implements a priority-based voting mechanism where projects accumulate votes from members, and funding is allocated to approved proposals.

## Features

- **Decentralized Governance**: Member-based voting system for democratic decision-making
- **Project Proposal System**: Submit detailed research proposals with funding requirements
- **Priority-Based Voting**: Automatic priority calculation based on vote differentials
- **Treasury Management**: Transparent fund tracking and allocation
- **Vote Tracking**: Prevents double-voting and maintains voting history
- **Approval Thresholds**: Configurable minimum votes required for project approval
- **Funding Protection**: Ensures projects cannot be funded multiple times
- **Member Management**: Owner-controlled membership system

## Technical Specifications

### Blockchain Platform
- **Network**: Stacks
- **Language**: Clarity 3.0
- **Smart Contract**: GrantDAO.clar
- **Epoch**: Latest

### Contract Constants

| Constant | Value | Description |
|----------|-------|-------------|
| `min-approval-votes` | 3 | Minimum votes required for project approval |

### Error Codes

| Code | Name | Description |
|------|------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-not-member | Caller is not a DAO member |
| u102 | err-project-not-found | Project ID does not exist |
| u103 | err-already-voted | Member has already voted on this project |
| u104 | err-insufficient-funds | Treasury lacks sufficient funds |
| u105 | err-project-already-funded | Project has already received funding |
| u106 | err-project-not-approved | Project has not been approved by members |
| u107 | err-invalid-amount | Amount must be greater than zero |
| u108 | err-project-exists | Project already exists |
| u109 | err-voting-closed | Voting is closed for funded projects |

### Data Structures

#### Project Structure
```clarity
{
    proposer: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    requested-amount: uint,
    votes-for: uint,
    votes-against: uint,
    is-approved: bool,
    is-funded: bool,
    created-at: uint
}
```

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed (latest version)
- [Node.js](https://nodejs.org/) v16 or higher (for testing)
- [Stacks wallet](https://www.hiro.so/wallet) for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd GrantDAO
```

2. Navigate to the contract directory:
```bash
cd GrantDAO_contract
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

### Initialize the DAO

```clarity
;; Initialize treasury with initial funding (owner only)
(contract-call? .GrantDAO initialize-treasury u1000000)
```

### Member Management

```clarity
;; Add a new member (owner only)
(contract-call? .GrantDAO add-member 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Check if address is a member
(contract-call? .GrantDAO is-member 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Remove a member (owner only)
(contract-call? .GrantDAO remove-member 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Submit a Research Proposal

```clarity
;; Submit new project proposal (members only)
(contract-call? .GrantDAO submit-project
    "Blockchain Scalability Research"
    "Research into layer-2 scaling solutions for improved transaction throughput"
    u50000)
```

### Vote on Projects

```clarity
;; Vote for a project (members only)
(contract-call? .GrantDAO vote-on-project u1 true)

;; Vote against a project (members only)
(contract-call? .GrantDAO vote-on-project u1 false)

;; Check if you've voted on a project
(contract-call? .GrantDAO has-voted u1 tx-sender)
```

### Fund Approved Projects

```clarity
;; Allocate funds to approved project (owner only)
(contract-call? .GrantDAO allocate-funds u1)
```

### Query Project Information

```clarity
;; Get project details
(contract-call? .GrantDAO get-project u1)

;; Get project priority score
(contract-call? .GrantDAO get-project-priority u1)

;; Get treasury balance
(contract-call? .GrantDAO get-treasury-balance)

;; Get total number of projects
(contract-call? .GrantDAO get-total-projects)
```

### Contribute to Treasury

```clarity
;; Anyone can contribute to the treasury
(contract-call? .GrantDAO contribute-to-treasury u100000)
```

## Contract Functions Documentation

### Public Functions

#### `initialize-treasury (amount uint)`
Initializes or adds funds to the DAO treasury.
- **Access**: Owner only
- **Parameters**: `amount` - Amount to add to treasury
- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only`

#### `add-member (member principal)`
Adds a new member to the DAO.
- **Access**: Owner only
- **Parameters**: `member` - Principal address to add
- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only`

#### `remove-member (member principal)`
Removes a member from the DAO.
- **Access**: Owner only
- **Parameters**: `member` - Principal address to remove
- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only`

#### `submit-project (title description requested-amount)`
Submits a new research project proposal.
- **Access**: Members only
- **Parameters**:
  - `title` - Project title (max 100 characters)
  - `description` - Project description (max 500 characters)
  - `requested-amount` - Funding amount requested
- **Returns**: `(ok project-id)` on success
- **Errors**: `err-not-member`, `err-invalid-amount`

#### `vote-on-project (project-id vote-for)`
Casts a vote on a project proposal.
- **Access**: Members only
- **Parameters**:
  - `project-id` - ID of project to vote on
  - `vote-for` - true for yes, false for no
- **Returns**: `(ok true)` on success
- **Errors**: `err-not-member`, `err-project-not-found`, `err-already-voted`, `err-voting-closed`

#### `allocate-funds (project-id)`
Allocates treasury funds to an approved project.
- **Access**: Owner only
- **Parameters**: `project-id` - ID of project to fund
- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only`, `err-project-not-found`, `err-project-not-approved`, `err-project-already-funded`, `err-insufficient-funds`

#### `contribute-to-treasury (amount)`
Allows anyone to contribute funds to the treasury.
- **Access**: Public
- **Parameters**: `amount` - Amount to contribute
- **Returns**: `(ok true)` on success
- **Errors**: `err-invalid-amount`

### Read-Only Functions

#### `is-member (address principal)`
Checks if an address is a DAO member.
- **Returns**: `bool` - true if member, false otherwise

#### `get-project (project-id uint)`
Retrieves complete project information.
- **Returns**: `(optional project-data)` - Project details or none

#### `get-project-priority (project-id uint)`
Gets the calculated priority score for a project.
- **Returns**: `uint` - Priority score (votes-for minus votes-against)

#### `get-treasury-balance ()`
Returns the current treasury balance.
- **Returns**: `uint` - Current balance

#### `get-total-projects ()`
Returns the total number of projects submitted.
- **Returns**: `uint` - Total project count

#### `has-voted (project-id voter)`
Checks if a member has voted on a specific project.
- **Returns**: `bool` - true if voted, false otherwise

#### `get-vote (project-id voter)`
Retrieves a member's vote on a project.
- **Returns**: `(optional vote-data)` - Vote details or none

## Deployment Guide

### Deploy to Devnet

1. Start local devnet:
```bash
clarinet integrate
```

2. Deploy contract:
```bash
clarinet deployments apply -p deployments/default.devnet-plan.yaml
```

### Deploy to Testnet

1. Configure testnet settings in `settings/Testnet.toml`

2. Generate deployment plan:
```bash
clarinet deployments generate --testnet
```

3. Deploy to testnet:
```bash
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

### Deploy to Mainnet

1. Review and update `settings/Mainnet.toml`

2. Generate mainnet deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Deploy to mainnet:
```bash
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

## Security Notes

### Access Control
- Contract owner has privileged access to member management, treasury initialization, and fund allocation
- Only DAO members can submit proposals and vote
- Double-voting is prevented through vote tracking

### Treasury Security
- Treasury balance is tracked in contract state
- Funds cannot be allocated to unapproved projects
- Projects cannot receive funding multiple times
- Sufficient balance is verified before allocation

### Voting Mechanism
- Voting is closed once a project is funded
- Each member can vote only once per project
- Approval requires minimum threshold of 3 votes
- Priority is automatically calculated as vote differential

### Best Practices

1. **Member Verification**: Only add trusted members to the DAO
2. **Proposal Review**: Thoroughly review project proposals before voting
3. **Treasury Management**: Monitor treasury balance and funding allocations
4. **Owner Key Security**: Protect contract owner private keys carefully
5. **Testing**: Thoroughly test on devnet/testnet before mainnet deployment

### Known Limitations

- Contract owner has centralized control over member management and fund allocation
- No mechanism to remove or modify projects after submission
- Fixed minimum approval threshold (3 votes)
- No time limits on voting periods
- Treasury contributions are not tracked per contributor

### Recommended Audits

Before mainnet deployment:
- Smart contract security audit
- Economic model review
- Governance mechanism analysis
- Access control verification

## Contributing

Contributions are welcome! Please follow these guidelines:
1. Fork the repository
2. Create a feature branch
3. Write comprehensive tests
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with detailed description

## License

This project is licensed under the MIT License.

## Support

For questions, issues, or feature requests:
- Open an issue on the repository
- Review existing documentation
- Check Clarity language documentation at https://docs.stacks.co/clarity

## Acknowledgments

Built with Clarity smart contract language on the Stacks blockchain, leveraging Bitcoin's security for decentralized research funding allocation.

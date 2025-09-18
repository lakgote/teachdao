# TeachDAO - Collective Decision-Making for School Governance 🗂️

## Overview

TeachDAO is a decentralized autonomous organization (DAO) built on the Stacks blockchain using Clarity smart contracts. It enables collective decision-making for school governance, empowering teachers, administrators, and stakeholders to participate in transparent and democratic decision-making processes.

## Features

### Core Functionality
- **Proposal Creation**: Teachers and administrators can submit governance proposals
- **Voting System**: Democratic voting mechanism with weighted participation
- **Member Management**: Registration and management of DAO members
- **Proposal Execution**: Automatic execution of approved proposals
- **Transparency**: All decisions and votes are recorded on-chain

### Smart Contracts
- **governance.clar**: Core DAO governance logic for proposals and voting
- **membership.clar**: Member registration and management system

## How It Works

1. **Member Registration**: Teachers and school stakeholders register as DAO members
2. **Proposal Submission**: Members can submit governance proposals with descriptions and execution details
3. **Voting Period**: Open voting period where members cast their votes
4. **Proposal Execution**: Successful proposals are automatically executed
5. **Record Keeping**: All activities are permanently recorded on the blockchain

## Use Cases

- **Budget Allocation**: Decide on school budget distribution
- **Policy Changes**: Vote on new school policies and procedures
- **Resource Management**: Allocate teaching resources and materials
- **Event Planning**: Organize school events and activities
- **Curriculum Updates**: Vote on curriculum changes and improvements

## Technical Stack

- **Blockchain**: Stacks (Bitcoin L2)
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Vitest

## Getting Started

### Prerequisites
- Clarinet CLI
- Node.js and npm
- Git

### Installation
```bash
git clone https://github.com/lakgote/teachdao.git
cd teachdao
npm install
```

### Running Tests
```bash
npm test
```

### Contract Deployment
```bash
clarinet check
clarinet deploy
```

## Contract Architecture

### Governance Contract
Handles proposal creation, voting, and execution with features like:
- Proposal lifecycle management
- Weighted voting system
- Quorum requirements
- Time-based voting periods

### Membership Contract
Manages DAO membership with features like:
- Member registration
- Role assignment
- Voting power calculation
- Member status tracking

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## License

This project is licensed under the MIT License.

## Contact

For questions and support, please open an issue on GitHub.

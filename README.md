# Trade Show Exhibitor Management

A blockchain-based event coordination platform managing booth assignments, vendor contracts, setup scheduling, and payment processing for trade show exhibitions.

## Overview

This smart contract system provides a decentralized solution for managing trade show exhibitor operations, ensuring transparent booth allocation, automated contract management, streamlined setup coordination, and secure payment processing. The platform enhances efficiency and accountability in trade show event management through immutable record-keeping and automated workflows.

## Features

### Core Functionality

- **Booth Assignment Management**: Allocate and track exhibition booth spaces
- **Vendor Contract Management**: Create, track, and enforce vendor agreements
- **Setup Scheduling**: Coordinate exhibitor setup and teardown timelines
- **Payment Processing**: Manage deposits, payments, and refunds
- **Exhibitor Registration**: Complete exhibitor profile and documentation management
- **Resource Allocation**: Track booth amenities and special requirements

### Smart Contract Capabilities

- **Booth Allocation**: Fair and transparent booth assignment system
- **Contract Tracking**: Immutable vendor contract records
- **Schedule Coordination**: Automated setup slot management
- **Payment Verification**: Secure payment tracking and confirmation
- **Exhibitor Profiles**: Comprehensive exhibitor information storage
- **Event Management**: Multi-event exhibitor tracking

## Technical Architecture

### Contract Structure

The system consists of the following contract:

- **exhibitor-coordinator**: Main coordination contract managing booth assignments, vendor contracts, scheduling, and payment processing

### Data Models

- **Exhibitor Records**: Company info, contact details, event history
- **Booth Assignments**: Booth number, size, location, amenities
- **Vendor Contracts**: Terms, dates, fees, special requirements
- **Setup Schedules**: Time slots, resource needs, completion status
- **Payment Records**: Deposits, balances, payment status, refunds

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks blockchain wallet for deployment

### Setup

```bash
# Clone the repository
git clone https://github.com/jameskacy202/Trade-show-exhibitor-management.git

# Navigate to project directory
cd Trade-show-exhibitor-management

# Run contract checks
clarinet check

# Run tests
clarinet test
```

## Usage

### Deployment

```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

### Contract Interactions

#### Register an Exhibitor

```clarity
(contract-call? .exhibitor-coordinator register-exhibitor 
  "Company Name" 
  "contact@company.com" 
  "Industry")
```

#### Assign Booth

```clarity
(contract-call? .exhibitor-coordinator assign-booth 
  u1 
  "A-101" 
  u100)
```

#### Process Payment

```clarity
(contract-call? .exhibitor-coordinator process-payment 
  u1 
  u5000)
```

#### Schedule Setup

```clarity
(contract-call? .exhibitor-coordinator schedule-setup 
  u1 
  u1234567890 
  u2)
```

## Contract Functions

### Public Functions

- `register-exhibitor`: Register new trade show exhibitors
- `assign-booth`: Allocate booth spaces to exhibitors
- `create-contract`: Generate vendor contracts
- `process-payment`: Record exhibitor payments
- `schedule-setup`: Assign setup time slots
- `confirm-setup-completion`: Mark setup as complete
- `request-refund`: Process refund requests
- `update-booth-status`: Change booth availability
- `add-booth-amenity`: Add amenities to booths
- `cancel-registration`: Cancel exhibitor registration

### Read-Only Functions

- `get-exhibitor-info`: Retrieve exhibitor details
- `get-booth-assignment`: Check booth allocation
- `get-contract-details`: View contract information
- `get-payment-status`: Check payment records
- `get-setup-schedule`: View setup timeslot
- `get-booth-availability`: Check available booths
- `get-total-exhibitors`: Count registered exhibitors
- `get-revenue-total`: Calculate total payments

## Security Considerations

- **Access Control**: Role-based permissions for organizers and exhibitors
- **Payment Security**: Secure payment tracking and verification
- **Contract Enforcement**: Immutable contract terms
- **Audit Trail**: Complete transaction history
- **Refund Protection**: Controlled refund processing

## Testing

```bash
# Run all tests
clarinet test

# Run specific test file
clarinet test tests/exhibitor-coordinator_test.ts
```

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## License

MIT License - see LICENSE file for details

## Support

For questions or issues:
- Open an issue on GitHub
- Contact the development team

## Acknowledgments

Built with Clarity smart contract language on the Stacks blockchain, providing secure and transparent trade show management coordination.

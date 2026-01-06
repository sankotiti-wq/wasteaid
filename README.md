
## Overview

WasteAid is a decentralized food waste redistribution smart contract built on the Stacks blockchain using Clarity. The platform connects food donors (restaurants, grocery stores, caterers) with recipients (food banks, shelters, community kitchens) to reduce food waste and combat hunger through transparent, verifiable blockchain-based matching.

## Problem Statement

Every year, millions of tons of edible food are wasted while communities face food insecurity. WasteAid addresses this by creating a trustless, transparent system where donors can list surplus food, recipients can claim donations, and all parties benefit from an immutable record of their contributions and impact.

## Core Features

### Donor Management
- Register as a verified food donor with business details
- List available food donations with quantity, category, and expiration tracking
- Update donation status and availability in real-time
- Track total contributions and reputation score
- Manage pickup windows and location information

### Recipient Management
- Register as a verified recipient organization
- Browse available food donations by category and location
- Claim donations based on capacity and need
- Track total food received and distribution impact
- Build reputation through successful pickups

### Matching System
- Automated matching between donors and recipients
- Priority-based allocation for urgent expiring food
- Quantity tracking and verification
- Status management throughout the donation lifecycle
- Historical record of all completed redistributions

### Reputation & Incentives
- Reputation scoring for both donors and recipients
- Reliability tracking based on completed transactions
- Impact metrics for transparency and accountability
- Incentive mechanisms to encourage consistent participation

## Technical Architecture

### Data Structures

**Donors**: Business name, contact info, location, total donations, reputation score, registration status

**Recipients**: Organization name, capacity, type, total received, reputation score, verification status

**Donations**: Food category, quantity, expiration date, donor info, status, pickup details

**Matches**: Donor-recipient pairing, donation details, timestamps, completion status

### Key Functions

- Donor and recipient registration with validation
- Donation listing with complete metadata
- Claim processing with capacity checks
- Match confirmation and completion
- Status updates throughout donation lifecycle
- Reputation calculation and updates
- Query functions for browsing and analytics

## Smart Contract Design

The WasteAid contract is implemented as a single, self-contained Clarity smart contract with no external dependencies. All logic is contained within the contract, ensuring simplicity, security, and ease of auditing.

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity smart contracts
- Node.js and npm (for testing)

### Installation

```bash
cd wasteaid
clarinet check
```

### Testing

```bash
clarinet test
```

## Use Cases

1. **Restaurant Surplus**: A restaurant lists leftover prepared meals at end of service, local shelter claims and picks up within 2 hours

2. **Grocery Expiring Produce**: Supermarket lists produce nearing expiration, food bank claims bulk quantity for immediate distribution

3. **Event Catering Excess**: Catering company has surplus from cancelled event, community kitchen claims for meal programs

4. **Bakery Daily Surplus**: Bakery lists unsold bread daily, multiple recipients coordinate regular pickups

## Impact Metrics

- Total pounds of food redistributed
- Number of meals provided
- Waste diverted from landfills
- Carbon footprint reduction
- Community organizations supported
- Consistent donor participation rate

## Security Considerations

- Owner-only administrative functions
- Input validation on all user submissions
- Status checks to prevent invalid state transitions
- Quantity verification to prevent over-claiming
- Reputation system to discourage bad actors

## Future Enhancements

While the current implementation focuses on core matching functionality, potential expansions include:
- Geographic radius filtering
- Category-specific preferences
- Scheduled recurring donations
- Multi-recipient splitting
- Integration with logistics providers

## License

MIT License

## Contributing

Contributions welcome. Please ensure all code passes `clarinet check` before submitting.

## Contact

For questions or support regarding WasteAid implementation, please open an issue in the project repository.

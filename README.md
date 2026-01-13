# AutoShift

Autonomous mobility protocol tracking self-driving tech adoption, vehicle autonomy advancement, and next-gen transportation infrastructure development.

## Overview

AutoShift is a comprehensive smart contract built on the Stacks blockchain using Clarity that enables transparent tracking and management of autonomous vehicle adoption, manufacturer certification, vehicle autonomy level progression, and transportation infrastructure development. The protocol provides a decentralized registry for autonomous vehicles, manufacturers, and infrastructure projects while tracking technology adoption metrics across regions.

## Features

### Vehicle Management
- Register autonomous vehicles with manufacturer association
- Track vehicle autonomy levels based on SAE International standards (Levels 0-5)
- Record and update vehicle mileage
- Transfer vehicle ownership between principals
- Upgrade vehicle autonomy levels with historical tracking
- Activate/deactivate vehicles

### Manufacturer Registry
- Self-registration system for vehicle manufacturers
- Certification mechanism for verified manufacturers (owner-controlled)
- Track total vehicles per manufacturer
- Registration date tracking

### Infrastructure Projects
- Create and manage transportation infrastructure projects
- Track project status (planned, in-progress, completed)
- Record project details including location, type, and budget
- Support for various project types: charging stations, smart roads, 5G networks, etc.

### Adoption Metrics
- Record technology adoption metrics by region
- Track market penetration, safety incidents, and efficiency data
- Time-stamped metric recording for historical analysis

### Autonomy Level Tracking
- Full compliance with SAE J3016 autonomy levels (0-5)
- Historical upgrade tracking with verification
- Previous and new level comparison

## Technical Specifications

**Blockchain:** Stacks
**Language:** Clarity
**Clarity Version:** 3
**Epoch:** Latest

### SAE Autonomy Levels

The contract implements the standard SAE International J3016 autonomous vehicle classification:

- **Level 0:** No Automation - Full manual control
- **Level 1:** Driver Assistance - Single automated system (e.g., cruise control)
- **Level 2:** Partial Automation - Multiple automated systems working together
- **Level 3:** Conditional Automation - Vehicle can handle most driving with human override
- **Level 4:** High Automation - Vehicle can handle all driving in specific conditions
- **Level 5:** Full Automation - Complete autonomous operation in all conditions

### Error Codes

- `u100` - Owner-only operation
- `u101` - Resource not found
- `u102` - Resource already exists
- `u103` - Invalid autonomy level
- `u104` - Unauthorized operation
- `u105` - Invalid status

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks CLI](https://docs.stacks.co/docs/write-smart-contracts/cli-wallet-quickstart)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd AutoShift
```

2. Navigate to the contract directory:
```bash
cd AutoShift_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run Clarinet tests:
```bash
clarinet test
```

5. Start local development environment:
```bash
clarinet integrate
```

## Usage Examples

### Register as a Manufacturer

```clarity
(contract-call? .AutoShift register-manufacturer "Tesla Motors")
```

### Register an Autonomous Vehicle

```clarity
(contract-call? .AutoShift register-vehicle
  u1                    ;; vehicle-id
  "Model S Plaid"       ;; model
  u2                    ;; autonomy-level (Level 2)
)
```

### Upgrade Vehicle Autonomy Level

```clarity
(contract-call? .AutoShift upgrade-autonomy-level
  u1     ;; vehicle-id
  u3     ;; new-level (upgrading to Level 3)
  u1     ;; upgrade-id
)
```

### Create Infrastructure Project

```clarity
(contract-call? .AutoShift create-infrastructure-project
  u1                           ;; project-id
  "Downtown Charging Hub"      ;; name
  "San Francisco, CA"          ;; location
  "charging-station"           ;; project-type
  u1000000                     ;; budget (in microSTX)
)
```

### Update Project Status

```clarity
(contract-call? .AutoShift update-project-status
  u1                ;; project-id
  "completed"       ;; new-status
)
```

### Transfer Vehicle Ownership

```clarity
(contract-call? .AutoShift transfer-vehicle
  u1                                    ;; vehicle-id
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; new-owner
)
```

### Update Vehicle Mileage

```clarity
(contract-call? .AutoShift update-mileage
  u1        ;; vehicle-id
  u25000    ;; miles-driven
)
```

### Record Adoption Metrics

```clarity
(contract-call? .AutoShift record-adoption-metric
  u1                      ;; metric-id
  "market-penetration"    ;; metric-type
  u15                     ;; value (e.g., 15% market share)
  "California"            ;; region
)
```

## Contract Functions Documentation

### Public Functions

#### Manufacturer Management

**`register-manufacturer`**
```clarity
(define-public (register-manufacturer (name (string-ascii 100))))
```
Registers the transaction sender as a new manufacturer. Returns error if manufacturer already exists.

**`certify-manufacturer`** (Owner Only)
```clarity
(define-public (certify-manufacturer (manufacturer principal)))
```
Certifies a registered manufacturer. Only callable by contract owner.

#### Vehicle Management

**`register-vehicle`**
```clarity
(define-public (register-vehicle
  (vehicle-id uint)
  (model (string-ascii 50))
  (autonomy-level uint)))
```
Registers a new autonomous vehicle. Caller must be a registered manufacturer. Vehicle ID must be unique.

**`transfer-vehicle`**
```clarity
(define-public (transfer-vehicle (vehicle-id uint) (new-owner principal)))
```
Transfers vehicle ownership. Only current owner can transfer.

**`upgrade-autonomy-level`**
```clarity
(define-public (upgrade-autonomy-level
  (vehicle-id uint)
  (new-level uint)
  (upgrade-id uint)))
```
Upgrades vehicle to a higher autonomy level. Only the manufacturer can upgrade. New level must be higher than current level and not exceed Level 5.

**`update-mileage`**
```clarity
(define-public (update-mileage (vehicle-id uint) (miles uint)))
```
Updates vehicle mileage. Only vehicle owner can update.

**`deactivate-vehicle`**
```clarity
(define-public (deactivate-vehicle (vehicle-id uint)))
```
Deactivates a vehicle. Only manufacturer can deactivate.

#### Infrastructure Management

**`create-infrastructure-project`**
```clarity
(define-public (create-infrastructure-project
  (project-id uint)
  (name (string-ascii 100))
  (location (string-ascii 100))
  (project-type (string-ascii 50))
  (budget uint)))
```
Creates a new infrastructure project with status "planned".

**`update-project-status`**
```clarity
(define-public (update-project-status
  (project-id uint)
  (new-status (string-ascii 20))))
```
Updates project status. Valid statuses: "planned", "in-progress", "completed". Only project creator can update. Automatically sets completion date when status becomes "completed".

#### Metrics Management

**`record-adoption-metric`**
```clarity
(define-public (record-adoption-metric
  (metric-id uint)
  (metric-type (string-ascii 50))
  (value uint)
  (region (string-ascii 50))))
```
Records a technology adoption metric with timestamp and regional data.

### Read-Only Functions

**`get-vehicle`**
```clarity
(define-read-only (get-vehicle (vehicle-id uint)))
```
Returns vehicle details including manufacturer, model, autonomy level, registration date, mileage, and active status.

**`get-vehicle-owner`**
```clarity
(define-read-only (get-vehicle-owner (vehicle-id uint)))
```
Returns current vehicle owner.

**`get-manufacturer`**
```clarity
(define-read-only (get-manufacturer (manufacturer principal)))
```
Returns manufacturer details including name, registration date, total vehicles, and certification status.

**`get-infrastructure-project`**
```clarity
(define-read-only (get-infrastructure-project (project-id uint)))
```
Returns project details including creator, name, location, type, status, dates, and budget.

**`get-adoption-metric`**
```clarity
(define-read-only (get-adoption-metric (metric-id uint)))
```
Returns adoption metric data including recorder, type, value, timestamp, and region.

**`get-autonomy-upgrade`**
```clarity
(define-read-only (get-autonomy-upgrade (vehicle-id uint) (upgrade-id uint)))
```
Returns upgrade history for a specific vehicle upgrade.

**`get-total-vehicles`**
```clarity
(define-read-only (get-total-vehicles))
```
Returns total number of registered vehicles.

**`get-total-infrastructure-projects`**
```clarity
(define-read-only (get-total-infrastructure-projects))
```
Returns total number of infrastructure projects.

**`get-total-manufacturers`**
```clarity
(define-read-only (get-total-manufacturers))
```
Returns total number of registered manufacturers.

**`is-manufacturer-certified`**
```clarity
(define-read-only (is-manufacturer-certified (manufacturer principal)))
```
Returns certification status of a manufacturer.

**`get-contract-owner`**
```clarity
(define-read-only (get-contract-owner))
```
Returns the contract owner principal.

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `AutoShift_contract/settings/Testnet.toml`

2. Check contract syntax:
```bash
clarinet check
```

3. Deploy to testnet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `AutoShift_contract/settings/Mainnet.toml`

2. Thoroughly test on testnet before mainnet deployment

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

### Deployment Checklist

- [ ] All unit tests passing
- [ ] Integration tests completed
- [ ] Security audit performed
- [ ] Testnet deployment successful
- [ ] Contract verified on explorer
- [ ] Documentation complete
- [ ] Emergency procedures established

## Security Considerations

### Access Control

- **Owner-Only Functions:** Only contract owner can certify manufacturers
- **Manufacturer Authorization:** Only registered manufacturers can register vehicles and upgrade autonomy levels
- **Ownership Verification:** Vehicle transfers and mileage updates require ownership proof
- **Creator Permissions:** Infrastructure project updates restricted to project creators

### Best Practices

1. **Immutable Data:** Vehicle and manufacturer registration data is permanent once created
2. **Upgrade Validation:** Autonomy level upgrades must be progressive (can only increase) and capped at Level 5
3. **Unique Identifiers:** All IDs (vehicle-id, project-id, metric-id) must be unique
4. **Authorization Checks:** All state-changing operations verify caller permissions

### Known Limitations

- Vehicle IDs must be managed off-chain to ensure uniqueness
- No built-in mechanism to remove or delete vehicles (only deactivation)
- Project status changes are unrestricted in terms of valid status strings
- No automatic validation of metric values or types
- Mileage can be set to any value without validation of increase

### Audit Recommendations

Before production deployment:
- Conduct professional smart contract audit
- Implement comprehensive test coverage
- Add additional validation for metric types and project statuses
- Consider implementing role-based access control (RBAC)
- Add events/logging for critical state changes
- Implement upgrade patterns for future improvements

## Data Structures

### Vehicle Data
```clarity
{
  manufacturer: principal,
  model: (string-ascii 50),
  autonomy-level: uint,
  registration-date: uint,
  last-updated: uint,
  miles-driven: uint,
  active: bool
}
```

### Manufacturer Data
```clarity
{
  name: (string-ascii 100),
  registration-date: uint,
  total-vehicles: uint,
  certified: bool
}
```

### Infrastructure Project Data
```clarity
{
  creator: principal,
  name: (string-ascii 100),
  location: (string-ascii 100),
  project-type: (string-ascii 50),
  status: (string-ascii 20),
  start-date: uint,
  completion-date: (optional uint),
  budget: uint
}
```

### Adoption Metric Data
```clarity
{
  recorder: principal,
  metric-type: (string-ascii 50),
  value: uint,
  timestamp: uint,
  region: (string-ascii 50)
}
```

### Autonomy Upgrade Data
```clarity
{
  previous-level: uint,
  new-level: uint,
  upgrade-date: uint,
  verified-by: principal
}
```

## Development

### Project Structure

```
AutoShift/
├── AutoShift_contract/
│   ├── contracts/
│   │   └── AutoShift.clar          # Main smart contract
│   ├── settings/
│   │   ├── Devnet.toml             # Development network config
│   │   ├── Testnet.toml            # Testnet configuration
│   │   └── Mainnet.toml            # Mainnet configuration
│   ├── Clarinet.toml               # Project configuration
│   ├── package.json                # Node.js dependencies
│   └── tsconfig.json               # TypeScript configuration
└── README.md                        # This file
```

### Running Tests

Create test files in the `tests/` directory:

```bash
clarinet test
```

### Console Testing

Launch interactive console:

```bash
clarinet console
```

Example console commands:
```clarity
;; Register manufacturer
(contract-call? .AutoShift register-manufacturer "Waymo")

;; Check manufacturer
(contract-call? .AutoShift get-manufacturer tx-sender)

;; Register vehicle
(contract-call? .AutoShift register-vehicle u1 "Waymo One" u4)
```

## Use Cases

### Fleet Management
- Autonomous taxi companies tracking vehicle fleet
- Monitoring autonomy level distribution across fleet
- Recording operational mileage for maintenance scheduling

### Regulatory Compliance
- Government tracking of autonomous vehicle deployment
- Certification of manufacturers meeting safety standards
- Regional adoption metric reporting

### Infrastructure Planning
- Municipal tracking of charging station deployment
- Smart road infrastructure project management
- Budget allocation and completion tracking

### Research and Analytics
- Market penetration analysis by region
- Safety incident tracking and reporting
- Technology adoption trend analysis

### Insurance and Liability
- Verifiable autonomy level for premium calculation
- Historical upgrade tracking for risk assessment
- Mileage verification for usage-based insurance

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with detailed description

## License

[Specify your license here]

## Support

For issues, questions, or contributions, please open an issue in the repository.

## Changelog

### Version 1.0.0
- Initial release
- Vehicle registration and management
- Manufacturer registry with certification
- Infrastructure project tracking
- Adoption metrics recording
- Autonomy level upgrade system

## Acknowledgments

- Built on [Stacks blockchain](https://www.stacks.co/)
- Implements SAE J3016 autonomy standards
- Powered by [Clarity smart contract language](https://clarity-lang.org/)

# Smart Contract Public Environmental Monitoring Network

A decentralized environmental monitoring system built on Stacks blockchain using Clarity smart contracts. This network enables transparent, immutable tracking of environmental data across multiple domains.

## System Overview

The Environmental Monitoring Network consists of five specialized smart contracts that work together to provide comprehensive environmental data collection and analysis:

### 1. Air Quality Measurement Contract (`air-quality.clar`)
- Tracks pollution levels (PM2.5, PM10, CO2, NO2, O3)
- Issues automated health advisories based on AQI thresholds
- Maintains historical pollution data
- Supports multiple monitoring stations

### 2. Noise Pollution Monitoring Contract (`noise-pollution.clar`)
- Measures sound levels in decibels
- Monitors areas near airports, highways, and industrial zones
- Tracks noise violations and compliance
- Generates noise pollution reports

### 3. Soil Contamination Testing Contract (`soil-contamination.clar`)
- Monitors brownfield sites and contaminated areas
- Tracks environmental remediation progress
- Records contaminant levels and types
- Manages cleanup milestones and certifications

### 4. Groundwater Quality Assessment Contract (`groundwater-quality.clar`)
- Tests well water and aquifer health
- Monitors rural community water sources
- Tracks contamination levels and water safety
- Issues water quality advisories

### 5. Urban Heat Island Monitoring Contract (`urban-heat-island.clar`)
- Tracks temperature variations across urban areas
- Coordinates cooling initiatives and interventions
- Monitors heat island intensity
- Supports climate adaptation planning

## Key Features

- **Decentralized Data Storage**: All environmental data is stored immutably on the blockchain
- **Automated Alerts**: Smart contracts automatically issue advisories when thresholds are exceeded
- **Public Transparency**: All data is publicly accessible and verifiable
- **Standardized Reporting**: Consistent data formats across all monitoring types
- **Historical Tracking**: Complete audit trail of environmental changes over time

## Data Types and Standards

### Common Data Structures
- Location coordinates (latitude/longitude)
- Timestamp tracking
- Measurement units and precision
- Quality assurance flags
- Monitoring station metadata

### Threshold Management
- Configurable alert thresholds
- Multi-level warning systems
- Regulatory compliance tracking
- Emergency response triggers

## Contract Interactions

Each contract operates independently but follows consistent patterns:
- Data submission by authorized monitors
- Public data querying
- Threshold-based alerting
- Historical data retrieval
- Statistical analysis functions

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Stacks wallet for testing

### Installation
\`\`\`bash
git clone <repository-url>
cd environmental-monitoring-network
npm install
clarinet check
\`\`\`

### Testing
\`\`\`bash
npm test
\`\`\`

### Deployment
\`\`\`bash
clarinet deploy --testnet
\`\`\`

## Usage Examples

### Submitting Air Quality Data
\`\`\`clarity
(contract-call? .air-quality submit-measurement
{ latitude: 40.7128, longitude: -74.0060 }
{ pm25: u35, pm10: u45, co2: u410, no2: u25, o3: u60 }
u1640995200)
\`\`\`

### Querying Latest Measurements
\`\`\`clarity
(contract-call? .air-quality get-latest-measurement u1)
\`\`\`

### Checking Alert Status
\`\`\`clarity
(contract-call? .air-quality get-current-alert-level u1)
\`\`\`

## Data Privacy and Security

- All measurement data is public by design for transparency
- Station operator information is protected
- Access controls for administrative functions
- Data integrity verification mechanisms

## Contributing

1. Fork the repository
2. Create a feature branch
3. Add comprehensive tests
4. Submit a pull request

## License

MIT License - see LICENSE file for details

## Support

For technical support or questions about the Environmental Monitoring Network, please open an issue in the repository.

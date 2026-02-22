# Dependency Hell Package Manager PTSD Monitor

A Clarity smart contract system for chronicling and monitoring the psychological journey from optimistic `npm install` to manually resolving thousands of transitive dependency conflicts.

## Overview

This project consists of two interconnected smart contracts that humorously track and document the common frustrations developers face when dealing with modern JavaScript package managers and their infamous dependency resolution problems.

## System Architecture

### Contract 1: node-modules-black-hole-mass

Measures and tracks the ever-expanding mass of `node_modules` directories, documenting how simple "hello world" projects mysteriously require hundreds of megabytes of packages with numerous security vulnerabilities.

**Key Features:**
- Package size tracking and metrics
- Vulnerability counter for critical security issues
- Historical records of dependency bloat
- Project complexity measurements

**Core Functionality:**
- Record initial project setup statistics
- Track `node_modules` size growth over time
- Monitor vulnerability counts
- Calculate bloat ratios (dependencies vs actual code)
- Generate alerts when thresholds are exceeded

### Contract 2: peer-dependency-rage-quit-threshold

Detects and logs the critical moment when a developer reaches their breaking point, deletes `node_modules`, and desperately runs `npm install` hoping it magically fixes everything.

**Key Features:**
- Rage-quit event detection and logging
- Prayer-based fix attempt counter
- Developer sanity metrics
- Recovery success rate tracking

**Core Functionality:**
- Monitor dependency resolution failure events
- Track delete-and-reinstall cycles
- Record timeout instances during installation
- Measure time spent on dependency resolution
- Calculate probability of successful resolution

## Smart Contract Design

Both contracts are built with:
- **Clarity language** for secure, decidable smart contracts
- **Simple data structures** using maps and variables
- **Public functions** for recording events and querying data
- **Read-only functions** for retrieving statistics
- **Access controls** to ensure data integrity

## Use Cases

1. **Developer Therapy**: Track your pain points and share them with others who understand
2. **Project Management**: Monitor project complexity through dependency metrics
3. **Team Analytics**: Aggregate team-wide dependency management struggles
4. **Historical Records**: Maintain a permanent record of dependency resolution battles
5. **Community Support**: Build solidarity through shared experiences

## Technical Stack

- **Blockchain**: Stacks blockchain
- **Language**: Clarity
- **Development Tool**: Clarinet
- **Testing**: Clarinet test suite
- **Version Control**: Git

## Getting Started

### Prerequisites

- Clarinet installed on your system
- Basic understanding of Clarity smart contracts
- A sense of humor about package management

### Installation

```bash
# Clone the repository
git clone <repository-url>

# Navigate to project directory
cd Dependency-Hell-Package-Manager-PTSD-Monitor

# Check contracts
clarinet check

# Run tests
clarinet test
```

### Usage

Deploy the contracts to interact with the system, recording your dependency management experiences and querying historical data to see that you're not alone in this struggle.

## Data Models

### Node Modules Metrics
- Project identifier
- Total package size (MB)
- Number of dependencies
- Critical vulnerabilities count
- Lines of actual code vs dependency code ratio
- Timestamp of measurement

### Rage Quit Events
- Developer identifier
- Event timestamp
- Deletion count (how many times `node_modules` was nuked)
- Installation attempt number
- Success/failure indicator
- Time elapsed in dependency hell

## Security Considerations

While this project is largely satirical, the smart contracts follow security best practices:
- Input validation on all public functions
- Access control mechanisms
- Prevention of unauthorized data modification
- Safe arithmetic operations to prevent overflow

## Contributing

Contributions are welcome! If you've experienced dependency hell and want to add features or improve the tracking mechanisms, please submit a pull request.

## License

MIT License - Feel free to use this as a therapeutic tool for your team.

## Acknowledgments

Dedicated to every developer who has:
- Waited 45 minutes for `npm install` to complete
- Seen "ERESOLVE unable to resolve dependency tree"
- Deleted `node_modules` and `package-lock.json` out of desperation
- Wondered why a simple app needs 300MB of dependencies
- Questioned their career choices at 3 AM while fixing peer dependency conflicts

## Support

If you're currently experiencing dependency hell, remember:
1. You're not alone
2. It's not your fault
3. Try `rm -rf node_modules && npm install` (it might work this time)
4. Consider using this smart contract to document your journey

## Roadmap

- [ ] Support for other package managers (yarn, pnpm, etc.)
- [ ] Integration with CI/CD pipelines
- [ ] Real-time dependency conflict notifications
- [ ] Mental health metrics and wellness checks
- [ ] Support groups for developers in active dependency hell

---

*Remember: The real dependencies were the friends we made along the way... and the 847 transitive dependencies we didn't ask for.*

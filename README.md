
## Overview

BookFi is a decentralized eBook publishing platform built on the Stacks blockchain using Clarity smart contracts. The system provides authors with immutable ownership records, transparent royalty distribution, and direct reader engagement without intermediaries.

## Core Features

### Author Rights Management
- Register and verify author identities on-chain
- Establish immutable ownership records for published works
- Transfer or license publishing rights through blockchain transactions
- Maintain complete publication history with timestamps

### eBook Publishing
- Publish eBooks with metadata stored on-chain
- Set pricing, royalty structures, and distribution terms
- Update book information while preserving ownership history
- Support multiple editions and formats

### Sales and Distribution
- Direct peer-to-peer book purchases
- Automated royalty distribution to authors
- Track sales metrics and revenue on-chain
- Support for resale and lending with author-defined rules

### Reader Access Control
- Purchase verification through blockchain records
- Permanent access rights tied to wallet ownership
- Transfer purchased books between wallets
- Verify authentic copies and prevent piracy

## Technical Architecture

The BookFi smart contract implements a comprehensive publishing ecosystem with:

- **Author Registry**: Maintains verified author profiles and credentials
- **Book Catalog**: Stores book metadata, pricing, and availability
- **Sales Ledger**: Records all transactions and ownership transfers
- **Access Control**: Manages reader permissions and book access rights
- **Royalty System**: Automates payment distribution to authors

## How It Works

1. **Author Registration**: Writers register their identity and link their wallet
2. **Book Publication**: Authors publish books with metadata and pricing
3. **Reader Purchase**: Readers buy books directly from authors using STX
4. **Access Grant**: Smart contract grants permanent access to purchased content
5. **Royalty Distribution**: Authors receive payments instantly upon purchase
6. **Secondary Market**: Readers can resell or gift books with author consent

## Use Cases

- Independent authors publishing without traditional publishers
- Academic researchers sharing papers with proper attribution
- Digital artists distributing written content with provable ownership
- Educational institutions managing course materials and textbooks
- Communities creating collaborative works with shared royalties

## Benefits

### For Authors
- Complete ownership and control over published works
- Direct revenue without intermediary fees
- Transparent sales data and analytics
- Protection against unauthorized copying
- Flexible pricing and licensing models

### For Readers
- Verifiable authenticity of purchased content
- Permanent access tied to blockchain ownership
- Support authors directly
- Potential resale value for digital books
- Censorship-resistant access to content

## Smart Contract Functions

The BookFi contract provides functions for:
- Author registration and profile management
- Book publication and metadata updates
- Purchase transactions and access verification
- Royalty calculations and distributions
- Ownership transfers and licensing
- Sales analytics and reporting

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for testing
- Basic understanding of Clarity smart contracts

### Development Setup

```bash
# Check contract syntax
clarinet check

# Run tests
npm test

# Deploy to devnet
clarinet integrate
```

## Project Structure

```
bookfi/
├── contracts/
│   └── bookfi.clar           # Main smart contract
├── tests/
│   └── bookfi.test.ts        # Contract tests
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── docs/
│   ├── commit-message.txt
│   ├── pr-title.txt
│   └── pr-description.md
├── Clarinet.toml
├── package.json
└── README.md
```

## Security Considerations

- All ownership records are immutable once established
- Authors cannot modify published content retroactively
- Access rights are permanent and cannot be revoked by authors
- Smart contract has been designed to prevent double-spending
- Reader privacy is maintained through wallet-based identity

## Future Enhancements

- Multi-author collaborative publishing
- Subscription models for series and collections
- Rating and review system on-chain
- Cross-chain bridge for broader distribution
- Integration with decentralized storage (IPFS/Arweave)

## License

MIT License - See LICENSE file for details

## Contributing

Contributions welcome. Please submit pull requests with detailed descriptions of changes.

## Contact

For questions, issues, or collaboration opportunities, please open an issue on the repository.

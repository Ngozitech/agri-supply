# 🌱 FarmTrace - Agriculture Supply Chain Transparency

A comprehensive Stacks blockchain smart contract that provides end-to-end traceability for agricultural products from farm to consumer, ensuring food safety, authenticity, and supply chain transparency.

## 📋 Overview

FarmTrace revolutionizes agriculture supply chain management by creating immutable records of every product's journey. From planting to delivery, every step is tracked on-chain with environmental conditions, quality assessments, and ownership transfers, providing unprecedented transparency for consumers and accountability for producers.

## ✨ Features

- **Complete Traceability**: Track products through 6 supply chain stages
- **Multi-Actor System**: Support for farmers, processors, distributors, inspectors
- **Quality Assurance**: Inspector-verified quality scores and certifications
- **Environmental Monitoring**: Temperature and humidity tracking at each stage
- **Organic Certification**: Blockchain-verified organic product claims
- **Batch Processing**: Efficient handling of large-scale operations
- **Ownership Chain**: Clear custody tracking throughout supply chain
- **Consumer Verification**: Public authenticity checking for any product

## 🚜 Supply Chain Stages

1. **🌱 Planted** - Crop registered and planted by farmer
2. **🌾 Harvested** - Product harvested and initial processing
3. **🏭 Processed** - Manufacturing and value-added processing
4. **📦 Packaged** - Final packaging and labeling
5. **🚛 Shipped** - Transportation and distribution
6. **🏪 Delivered** - Final delivery to retailer/consumer

## 🚀 Quick Start

### Deploy Contract
```bash
clarinet check
clarinet test
clarinet deploy
```

### Core Workflow

1. **Setup**: Admin initializes contract and adds supply chain actors
2. **Registration**: Farmers create product records when planting
3. **Processing**: Products move through supply chain stages
4. **Quality Control**: Inspectors assess and score product quality
5. **Consumer Access**: Anyone can verify product authenticity

## 🔧 Key Functions

### For Platform Admin
- `initialize()` - Initialize the supply chain platform
- `add-actor(principal, role)` - Authorize farmers, processors, distributors, inspectors

### For Farmers
- `create-product(name, category, location, organic)` - Register new agricultural products
- `update-stage()` - Move products to harvested stage

### For Processors & Distributors  
- `update-stage(product-id, new-stage, location, temp, humidity, notes)` - Advance products through supply chain
- `transfer-ownership(product-id, new-owner)` - Change product custody
- `batch-stage-update(product-ids, stage, location)` - Process multiple products efficiently

### For Quality Inspectors
- `quality-inspection(product-id, score, notes)` - Assess and score product quality

### For Consumers & Public
- `verify-product-authenticity(product-id)` - Check if product is genuine
- `get-product-journey(product-id)` - View complete supply chain history
- `get-product(product-id)` - Get current product status and details

## 📊 Data Models

### Product Record
```clarity
{
  name: string-ascii,
  category: string-ascii,
  farmer: principal,
  origin-location: string-ascii,
  planted-date: uint,
  current-stage: uint,
  current-owner: principal,
  quality-score: uint,
  organic-certified: bool,
  created-at: uint
}
```

### Stage History
```clarity
{
  actor: principal,
  location: string-ascii,
  timestamp: uint,
  temperature: uint,
  humidity: uint,
  notes: string-ascii,
  verified: bool
}
```

### Quality Inspection
```clarity
{
  score: uint,              // 0-100 quality score
  timestamp: uint,
  notes: string-ascii
}
```

## 🎯 Use Cases

### Food Safety & Recalls
- **Contamination Tracing**: Instantly identify source of contaminated products
- **Rapid Response**: Quickly locate and remove affected products from shelves
- **Root Cause Analysis**: Track handling conditions that led to issues

### Consumer Trust & Transparency
- **Origin Verification**: Confirm where food was grown and processed
- **Organic Claims**: Blockchain-verified organic certification
- **Quality Assurance**: View independent quality inspection scores
- **Freshness Tracking**: Monitor storage conditions and handling

### Supply Chain Optimization
- **Inventory Management**: Track products in real-time across the chain
- **Quality Control**: Identify best-performing suppliers and processes
- **Compliance Documentation**: Automated regulatory reporting
- **Efficiency Analysis**: Optimize routes and reduce waste

## 🌍 Real-World Applications

- **Fresh Produce**: Vegetables, fruits from farm to grocery store
- **Organic Foods**: Certified organic product verification
- **Premium Products**: High-value crops like coffee, wine, specialty foods
- **Processed Foods**: Track ingredients through manufacturing
- **Export Agriculture**: International trade documentation and compliance
- **Meat & Dairy**: Livestock and dairy product traceability

## 🔒 Security Features

- **Input Validation**: Comprehensive data validation prevents malicious inputs
- **Role-Based Access**: Only authorized actors can update product stages
- **Immutable Records**: Historical data cannot be altered
- **Environmental Limits**: Reasonable temperature and humidity constraints
- **Quality Standards**: Standardized 0-100 scoring system
- **Ownership Verification**: Secure custody transfer requirements

## 🧪 Example Usage

```clarity
;; 1. Initialize platform
(contract-call? .agriculture-supply-chain initialize)

;; 2. Add supply chain actors
(contract-call? .agriculture-supply-chain add-actor 'SP1FARMER... "farmer")
(contract-call? .agriculture-supply-chain add-actor 'SP1PROCESSOR... "processor")
(contract-call? .agriculture-supply-chain add-actor 'SP1INSPECTOR... "inspector")

;; 3. Farmer creates product
(contract-call? .agriculture-supply-chain create-product
  "Organic Tomatoes" "Vegetable" "California Farm #1" true)

;; 4. Update to harvested stage
(contract-call? .agriculture-supply-chain update-stage
  u1 u2 "Packing Facility A" u22 u65 "Fresh harvest, excellent quality")

;; 5. Quality inspection
(contract-call? .agriculture-supply-chain quality-inspection
  u1 u95 "Premium grade tomatoes, perfect ripeness")

;; 6. Consumer verification
(contract-call? .agriculture-supply-chain verify-product-authenticity u1)

;; 7. View complete journey
(contract-call? .agriculture-supply-chain get-product-journey u1)
```

## 📈 Benefits

### For Consumers
- **Food Safety**: Know exactly where your food comes from
- **Authenticity**: Verify organic and premium product claims
- **Quality Assurance**: Access to independent quality assessments
- **Transparency**: Complete visibility into supply chain

### For Farmers
- **Premium Pricing**: Prove quality and organic practices
- **Direct Marketing**: Connect with quality-conscious consumers  
- **Brand Building**: Build reputation through transparent practices
- **Compliance**: Simplified regulatory documentation

### for Processors & Retailers
- **Risk Management**: Quickly identify and isolate problem products
- **Quality Control**: Track supplier performance and consistency
- **Consumer Trust**: Provide transparency that builds loyalty
- **Operational Efficiency**: Streamlined inventory and logistics

### For Regulators
- **Automated Compliance**: Real-time access to supply chain data
- **Rapid Response**: Quick action during food safety incidents
- **Data Analytics**: Identify trends and systemic issues
- **Enforcement**: Verifiable records for regulatory actions

## 🧪 Testing

```bash
# Run all tests
clarinet test

# Check contract syntax and security
clarinet check

# Run specific test suite
clarinet test tests/agriculture-tests.ts
```

## 🛠️ Development

### Prerequisites
- Clarinet CLI
- Understanding of supply chain management
- Basic Clarity language knowledge

### Project Structure
```
stacks-agri-supply-chain/
├── contracts/
│   └── agriculture-supply-chain.clar
├── tests/
│   └── agriculture-tests.ts
├── Clarinet.toml
└── README.md
```

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/quality-improvements`)
3. Add comprehensive tests for new functionality
4. Ensure all tests pass and contract is warning-free
5. Submit pull request with detailed description

## 🌟 Future Enhancements

- IoT sensor integration for automated data collection
- Mobile app for QR code scanning and verification
- Advanced analytics dashboard for supply chain insights
- Integration with existing ERP and inventory systems
- Multi-chain support for global supply chains
- AI-powered quality prediction models
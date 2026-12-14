# TariffForge

> Ruby library for calculating billable shipping weights (comparing actual and volumetric weight) and selecting shipping quotes across carriers, zones, and weight tiers using `BigDecimal` for exact decimal arithmetic.

![Static Badge](https://img.shields.io/badge/ruby-CC342D?style=for-the-badge&logo=ruby&logoColor=CC342D&logoSize=auto&labelColor=white) ![Static Badge](https://img.shields.io/badge/ruby%20gems-E9573F?style=for-the-badge&logo=rubygems&logoColor=E9573F&logoSize=auto&labelColor=white) ![Static Badge](https://img.shields.io/badge/rubo%20cop-000000?style=for-the-badge&logo=rubocop&logoColor=000000&logoSize=auto&labelColor=white) ![Static Badge](https://img.shields.io/badge/git-F05032?style=for-the-badge&logo=git&logoColor=F05032&logoSize=auto&labelColor=white) ![Static Badge](https://img.shields.io/badge/github-181717?style=for-the-badge&logo=github&logoColor=181717&logoSize=auto&labelColor=white) ![Static Badge](https://img.shields.io/badge/visual%20studio%20code-007ACC?style=for-the-badge&logo=visualstudiocode&logoColor=007ACC&logoSize=auto&labelColor=white) ![Static Badge](https://img.shields.io/badge/linux-FCC624?style=for-the-badge&logo=linux&logoColor=FCC624&logoSize=auto&labelColor=black) ![Static Badge](https://img.shields.io/badge/ubuntu-E95420?style=for-the-badge&logo=ubuntu&logoColor=E95420&logoSize=auto&labelColor=white)

`TariffForge` provides deterministic shipping rate calculation without floating-point rounding drift. It computes volumetric weight from package dimensions and volumetric divisor, compares it against actual weight to determine billable weight, validates shipment inputs (`TariffForge::InvalidShipmentError`), and evaluates matching carrier rate tiers to return the lowest-cost quote.

## Built With

- **Ruby** (`lib/tariff_forge.rb`)
- **BigDecimal** (`>= 4.1`) for exact currency and weight calculations
- **RSpec** (`>= 3.13`) for unit specifications
- **RuboCop** & **rubocop-rspec** for static code analysis and style enforcement

## Getting Started

Follow the steps below to run the library and test suite locally.

### Prerequisites

- Ruby installed (configured with `TargetRubyVersion: 4.0` in `.rubocop.yml`)
- Bundler installed

### Setup

Clone the repository and move into the project directory:

```bash
git clone https://github.com/aristides1000/tariff_forge.git
cd tariff_forge
```

### Install

Install dependencies with Bundler:

```bash
bundle install
```

### Usage

Load `lib/tariff_forge.rb` and calculate billable weight or shipping quotes:

```ruby
require_relative 'lib/tariff_forge'

billable = TariffForge.billable_weight(
  actual_weight_kg: 1.5,
  length_cm: 30,
  width_cm: 40,
  height_cm: 30,
  divisor: 5000
)

carrier_rates = [
  {
    name: 'DHL Express',
    tiers: [
      { zone: 'Z1', weight_range: (0.1..5.0), base_price: '120.50', per_extra_kg: '15.00', service: 'express',
        estimated_days: 1..2 }
    ]
  },
  {
    name: 'Estafeta Ground',
    tiers: [
      { zone: 'Z1', weight_range: (0.1..10.0), base_price: '85.00', per_extra_kg: '8.50', service: 'standard',
        estimated_days: 3..5 }
    ]
  }
]

shipment = { weight_kg: 2.0, length_cm: 20, width_cm: 20, height_cm: 20, zone: 'Z1' }
quote = TariffForge.quote(shipment: shipment, carrier_rates: carrier_rates)
```

### Run tests

Run RSpec and RuboCop:

```bash
bundle exec rspec
bundle exec rubocop
```

## Authors

👤 **Arístides José Molina Pérez**

- GitHub: [@aristides1000](https://github.com/aristides1000)
- Twitter: [@aristides_1000](https://twitter.com/aristides_1000)
- LinkedIn: [LinkedIn](https://www.linkedin.com/in/aristides-molina/)

## 🤝 Contributing

Contributions, issues, and feature requests are welcome!

Feel free to check the [issues page](../../issues/).

## Show your support

Give a ⭐️ if you like this project!

## Acknowledgments

- Built for shipping rate calculation workflows and decimal precision testing with `BigDecimal` and RSpec.

## 📝 License

This project is [CC0 1.0 Universal](LICENSE) licensed.

# frozen_string_literal: true

RSpec.shared_context 'with carrier rates' do
  let(:carrier_rates) do
    [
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
  end
end

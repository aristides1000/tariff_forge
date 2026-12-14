# frozen_string_literal: true

require_relative '../../lib/tariff_forge'

RSpec.describe TariffForge, '.billable_weight' do
  let(:dimensions) { { length_cm: 30, width_cm: 40, height_cm: 30, divisor: 5000 } }

  it 'elige el peso volumétrico cuando supera al peso real' do
    result = described_class.billable_weight(actual_weight_kg: 1.5, **dimensions)

    expect(result).to eq(BigDecimal('7.2'))
  end

  it 'lanza InvalidShipmentError si el peso real es inválido' do
    expect { described_class.billable_weight(actual_weight_kg: 0, **dimensions) }
      .to raise_error(TariffForge::InvalidShipmentError)
  end
end

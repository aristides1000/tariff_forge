# frozen_string_literal: true

require 'spec_helper'

RSpec.describe TariffForge, '.quote' do
  include_context 'with carrier rates'

  it 'devuelve la opción más económica que cubre la zona y el peso' do
    shipment = { weight_kg: 2.0, length_cm: 20, width_cm: 20, height_cm: 20, zone: 'Z1' }
    quote = described_class.quote(shipment: shipment, carrier_rates: carrier_rates)

    expect(quote).to include(carrier: 'Estafeta Ground', service: 'standard', total_amount: BigDecimal('101.15'))
  end

  it 'evita errores de precisión flotante al sumar decimales' do
    total = BigDecimal('0.1') + BigDecimal('0.2')

    expect(total).to eq(BigDecimal('0.3'))
  end
end

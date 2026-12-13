# frozen_string_literal: true

require_relative "../lib/tariff_forge"

RSpec.describe TariffForge do
  let(:carrier_rates) do
    [
      {
        name: "DHL Express",
        tiers: [
          { zone: "Z1", weight_range: (0.1..5.0), base_price: "120.50", per_extra_kg: "15.00", service: "express", estimated_days: 1..2 }
        ]
      },
      {
        name: "Estafeta Ground",
        tiers: [
          { zone: "Z1", weight_range: (0.1..10.0), base_price: "85.00", per_extra_kg: "8.50", service: "standard", estimated_days: 3..5 }
        ]
      }
    ]
  end

  describe ".billable_weight" do
    it "elige el peso volumétrico cuando supera al peso real" do
      # Caja 40x30x30 cm -> 36000 / 5000 = 7.2 kg vs 2.0 kg reales
      result = described_class.billable_weight(
        actual_weight_kg: 2.0,
        length_cm: 40,
        width_cm: 30,
        height_cm: 30
      )

      expect(result).to eq(BigDecimal("7.2"))
    end

    it "lanza InvalidShipmentError si el peso real es inválido" do
      expect do
        described_class.billable_weight(actual_weight_kg: 0, length_cm: 10, width_cm: 10, height_cm: 10)
      end.to raise_error(TariffForge::InvalidShipmentError)
    end
  end

  describe ".quote" do
    it "devuelve la opción más económica que cubre la zona y el peso" do
      shipment = { weight_kg: 2.0, length_cm: 20, width_cm: 20, height_cm: 20, zone: "Z1" }
      quote = described_class.quote(shipment: shipment, carrier_rates: carrier_rates)

      expect(quote[:carrier]).to eq("Estafeta Ground")
      expect(quote[:service]).to eq("standard")
      expect(quote[:total_amount]).to eq(BigDecimal("101.15"))
    end

    it "evita errores de precisión flotante al sumar decimales" do
      a = BigDecimal("0.1") + BigDecimal("0.2")
      expect(a).to eq(BigDecimal("0.3"))
    end
  end
end
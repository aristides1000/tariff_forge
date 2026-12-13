# frozen_string_literal: true

require "bigdecimal"

module TariffForge
  class InvalidShipmentError < StandardError; end

  def self.volumetric_weight(length_cm:, width_cm:, height_cm:, divisor: 5000)
    raice InvalidShipmentError, "Las dimensiones y el divisor deben ser positivos" if [length_cm, width_cm, height_cm, divisor].any? { |v| v.nil? || v <= 0 }

    (BigDecimal(length_cm.to_s) * BigDecimal(width_cm.to_s) * BigDecimal(height_cm.to_s)) / BigDecimal(divisor.to_s)
  end

  def self.billable_weight(actual_weight_kg:, length_cm:, width_cm:, height_cm:, divisor: 5000)
    actual = BigDecimal(actual_weight_kg.to_s)
    raise InvalidShipmentError, "El peso real debe ser mayor que cero" if actual <= 0

    volumetric = volumetric_weight(length_cm: length_cm, width_cm: width_cm, height_cm: height_cm, divisor: divisor)
    [actual, volumetric].max
  end

  def self.quote(shipment:, carrier_rates:)
    weight = billable_weight(
      actual_weight_kg: shipment.fetch(:weight_kg),
      length_cm: shipment.fetch(:length_cm),
      width_cm: shipment.fetch(:width_cm),
      height_cm: shipment.fetch(:height_cm),
      divisor: shipment.fetch(:divisor, 5000)
    )
    zone = shipment.fetch(:zone)
    quotes = carrier_rates.filter_map do |carrier|
      tier = carrier.fetch(:tiers).find { |t| t.fetch(:zone) == zone && t.fetch(:weight_range).cover?(weight) }
      next unless tier

      base_price = BigDecimal(tier.fetch(:base_price).to_s)
      per_kg = BigDecimal(tier.fetch(:per_extra_kg, "0").to_s)
      extra_kg = [weight - BigDecimal(tier.fetch(:weight_range).begin.to_s), BigDecimal("0")].max
      total = (base_price + (extra_kg * per_kg)).round(2)

      case { carrier: carrier.fetch(:name), service: tier.fetch(:service) }
      in { carrier: name, service: service }
        {
          carrier: name,
          service: service,
          billable_weight_kg: weight.round(2),
          total_amount: total,
          estimated_days: tier.fetch(:estimated_days)
        }
      end
    end

    quotes.min_by { |q| q[:total_amount] }
  end
end
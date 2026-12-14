# frozen_string_literal: true

require 'bigdecimal'

# Calculates billable weights and shipping quotes by carrier and tier.
module TariffForge
  class InvalidShipmentError < StandardError; end

  def self.billable_weight(actual_weight_kg:, length_cm:, width_cm:, height_cm:, divisor: 5000)
    validate_positive_inputs!(length_cm: length_cm, width_cm: width_cm, height_cm: height_cm, divisor: divisor)
    actual = BigDecimal(actual_weight_kg.to_s)
    raise InvalidShipmentError, 'El peso real debe ser mayor que cero' if actual <= 0

    volumetric = volumetric_weight(length_cm: length_cm, width_cm: width_cm, height_cm: height_cm, divisor: divisor)
    [actual, volumetric].max
  end

  def self.quote(shipment:, carrier_rates:)
    weight = billable_weight_from_shipment(shipment)
    zone = shipment.fetch(:zone)

    options = matching_options(carrier_rates: carrier_rates, zone: zone, weight: weight)
    options.min_by { |option| option[:total_amount] }
  end

  def self.validate_positive_inputs!(length_cm:, width_cm:, height_cm:, divisor:)
    invalid = [length_cm, width_cm, height_cm, divisor].any? { |v| v.nil? || v <= 0 }
    raise InvalidShipmentError, 'Las dimensiones y el divisor deben ser positivos' if invalid
  end
  private_class_method :validate_positive_inputs!

  def self.volumetric_weight(length_cm:, width_cm:, height_cm:, divisor:)
    (BigDecimal(length_cm.to_s) * BigDecimal(width_cm.to_s) * BigDecimal(height_cm.to_s)) / BigDecimal(divisor.to_s)
  end
  private_class_method :volumetric_weight

  def self.billable_weight_from_shipment(shipment)
    billable_weight(
      actual_weight_kg: shipment.fetch(:weight_kg),
      length_cm: shipment.fetch(:length_cm),
      width_cm: shipment.fetch(:width_cm),
      height_cm: shipment.fetch(:height_cm)
    )
  end
  private_class_method :billable_weight_from_shipment

  def self.matching_options(carrier_rates:, zone:, weight:)
    carrier_rates.flat_map do |carrier|
      matching_tiers(tiers: carrier.fetch(:tiers, []), zone: zone, weight: weight).map do |tier|
        build_option(carrier: carrier, tier: tier, weight: weight)
      end
    end
  end
  private_class_method :matching_options

  def self.matching_tiers(tiers:, zone:, weight:)
    tiers.select { |tier| tier[:zone] == zone && tier[:weight_range].cover?(weight) }
  end
  private_class_method :matching_tiers

  def self.build_option(carrier:, tier:, weight:)
    {
      carrier: carrier.fetch(:name),
      service: tier.fetch(:service),
      total_amount: tier_total(tier: tier, weight: weight)
    }
  end
  private_class_method :build_option

  def self.tier_total(tier:, weight:)
    base = BigDecimal(tier.fetch(:base_price).to_s)
    per_kg = BigDecimal(tier.fetch(:per_extra_kg, '0').to_s)
    start_weight = BigDecimal(tier.fetch(:weight_range).begin.to_s)
    extra_kg = [weight - start_weight, BigDecimal('0')].max

    base + (per_kg * extra_kg)
  end
  private_class_method :tier_total
end

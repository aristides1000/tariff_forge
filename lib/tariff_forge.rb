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
end
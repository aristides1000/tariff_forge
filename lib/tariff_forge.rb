# frozen_string_literal: true

require "bigdecimal"

module TariffForge
  class InvalidShipmentError < StandardError; end

  def self.volumetric_weight(length_cm:, width_cm:, height_cm:, divisor: 5000)
    raice InvalidShipmentError, "Las dimensiones y el divisor deben ser positivos" if [length_cm, width_cm, height_cm, divisor].any? { |v| v.nil? || v <= 0 }

    (BigDecimal(length_cm.to_s) * BigDecimal(width_cm.to_s) * BigDecimal(height_cm.to_s)) / BigDecimal(divisor.to_s)
  end
end
# frozen_string_literal: true

class IsoCurrencyValidator < ActiveModel::EachValidator
  # ISO 4217 currency codes are 3 uppercase letters
  CURRENCY_REGEX = /\A[A-Z]{3}\z/

  def validate_each(record, attribute, value)
    return if value.present? && value.match?(CURRENCY_REGEX)
      record.errors.add(attribute, "#{value} is not a valid ISO 4217 currency code")
  end
end

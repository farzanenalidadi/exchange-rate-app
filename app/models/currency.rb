# frozen_string_literal: true

class Currency
  include ActiveModel::Model

  attr_reader :code

  validates :code, presence: true, iso_currency: true


  def initialize(code:)
    @code = code&.upcase&.freeze
  end

  def ==(other)
    other.is_a?(Currency) && code == other.code
  end

  alias eql? ==

  def inspect
    "#<Currency code=#{code}>"
  end

  def to_s
    "#{code}"
  end

  def hash
    code.hash
  end

  def self.czk
    @czk ||= new(code: "CZK")
  end

end

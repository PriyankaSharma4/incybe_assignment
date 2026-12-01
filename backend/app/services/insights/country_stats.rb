module Insights
  # Min / max / average (plus median and quartiles) of active employees in a country.
  class CountryStats
    def self.call(country:)
      new(country).call
    end

    def initialize(country)
      @country = country
    end

    def call
      row = Employee.active.where(country: @country).pluck(*Aggregates::EXPRESSIONS).first
      Aggregates.build(row)
    end
  end
end

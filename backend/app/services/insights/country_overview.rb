module Insights
  # One row per country with data, for the dashboard's "where do we stand" table.
  class CountryOverview
    def self.call
      Employee.active.group(:country).pluck(:country, *Aggregates::EXPRESSIONS).map do |code, *row|
        meta = Employee::COUNTRIES.fetch(code, {})
        { country: code, name: meta[:name] || code, currency: meta[:currency] }.merge(Aggregates.build(row))
      end.sort_by { |r| [-r[:headcount], r[:country]] }
    end
  end
end

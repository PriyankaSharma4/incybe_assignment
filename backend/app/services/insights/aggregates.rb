module Insights
  # Shared SQL aggregates. Everything is computed inside PostgreSQL so the cost
  # is one pass over an index range, regardless of headcount.
  module Aggregates
    EXPRESSIONS = [
      "COUNT(*)",
      "MIN(salary_cents)",
      "MAX(salary_cents)",
      "AVG(salary_cents)",
      "PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY salary_cents)",
      "PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY salary_cents)",
      "PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY salary_cents)"
    ].map { |sql| Arel.sql(sql) }.freeze

    def self.build(row)
      count, min, max, avg, p25, median, p75 = row
      {
        headcount: count, min: to_major(min), max: to_major(max), average: to_major(avg),
        p25: to_major(p25), median: to_major(median), p75: to_major(p75)
      }
    end

    def self.to_major(cents)
      cents.nil? ? nil : (cents.to_f / 100).round(2)
    end
  end
end

module Insights
  # Employees paid more than `threshold` standard deviations away from the mean
  # of their job title within the same country. Window functions keep this to a
  # single query.
  class Outliers
    DEFAULT_THRESHOLD = 2.0
    DEFAULT_LIMIT = 20

    SQL = <<~SQL.squish.freeze
      SELECT id, full_name, job_title, salary_cents, avg_cents, (salary_cents - avg_cents) / sd AS z
      FROM (
        SELECT id, full_name, job_title, salary_cents,
               AVG(salary_cents) OVER w AS avg_cents,
               STDDEV_POP(salary_cents) OVER w AS sd
        FROM employees
        WHERE country = :country AND status = 'active'
        WINDOW w AS (PARTITION BY job_title)
      ) scored
      WHERE sd > 0 AND ABS(salary_cents - avg_cents) > :threshold * sd
      ORDER BY ABS(salary_cents - avg_cents) / sd DESC, id
      LIMIT :limit
    SQL

    def self.call(country:, threshold: DEFAULT_THRESHOLD, limit: DEFAULT_LIMIT)
      sql = Employee.sanitize_sql_array([SQL, { country: country, threshold: threshold, limit: limit }])
      Employee.connection.select_all(sql).to_a.map do |r|
        {
          id: r["id"].to_i, full_name: r["full_name"], job_title: r["job_title"],
          salary: Aggregates.to_major(r["salary_cents"]),
          title_average: Aggregates.to_major(r["avg_cents"]),
          z_score: r["z"].to_f.round(2)
        }
      end
    end
  end
end

require "benchmark"

# Bulk-loads synthetic employees.
#
# Performance notes (see docs/PERFORMANCE.md):
#   * name files are read once into memory
#   * rows are built in memory with a seeded RNG (deterministic, no DB round trips)
#   * insert_all in 5k batches inside one transaction skips per-row validation,
#     callbacks and INSERT statements; 10k rows take ~1s instead of ~30s+
class EmployeeSeeder
  BATCH_SIZE = 5_000
  SEED_DIR = Rails.root.join("db/seeds")
  HIRE_START = Date.new(2012, 1, 1)
  HIRE_SPAN_DAYS = (Date.new(2026, 6, 1) - HIRE_START).to_i

  # title => [department, min USD, max USD]
  TITLES = {
    "Software Engineer" => ["Engineering", 70_000, 140_000],
    "Senior Software Engineer" => ["Engineering", 110_000, 190_000],
    "Engineering Manager" => ["Engineering", 140_000, 230_000],
    "QA Engineer" => ["Engineering", 55_000, 110_000],
    "DevOps Engineer" => ["Engineering", 80_000, 160_000],
    "Data Scientist" => ["Data", 90_000, 170_000],
    "Product Manager" => ["Product", 100_000, 190_000],
    "Product Designer" => ["Design", 70_000, 140_000],
    "Marketing Specialist" => ["Marketing", 45_000, 95_000],
    "Sales Executive" => ["Sales", 50_000, 120_000],
    "Account Manager" => ["Sales", 55_000, 110_000],
    "HR Business Partner" => ["People", 60_000, 115_000],
    "Recruiter" => ["People", 50_000, 100_000],
    "Financial Analyst" => ["Finance", 60_000, 120_000],
    "Customer Support Specialist" => ["Support", 35_000, 70_000],
    "Operations Manager" => ["Operations", 80_000, 150_000]
  }.freeze

  # country => [pay level vs US, USD -> local currency rate]
  PROFILES = {
    "US" => [1.00, 1.0], "IN" => [0.25, 83.0], "GB" => [0.80, 0.79], "DE" => [0.85, 0.92],
    "FR" => [0.80, 0.92], "CA" => [0.85, 1.35], "AU" => [0.90, 1.50], "SG" => [0.90, 1.35],
    "JP" => [0.70, 150.0], "BR" => [0.35, 5.0]
  }.freeze

  def self.call(**options)
    new(**options).call
  end

  def initialize(count: 10_000, seed: 42, first_names_path: SEED_DIR.join("first_names.txt"),
                 last_names_path: SEED_DIR.join("last_names.txt"), io: $stdout)
    @count = count
    @seed = seed
    @first_names_path = first_names_path
    @last_names_path = last_names_path
    @io = io
  end

  def call
    rows = nil
    build_time = Benchmark.realtime { rows = build_rows }
    insert_time = Benchmark.realtime { replace_all(rows) }
    @io.puts format("Seeded %d employees (build %.2fs, insert %.2fs)", rows.size, build_time, insert_time)
    rows.size
  end

  # Pure in-memory; public so the benchmark task and specs can reuse it.
  def build_rows
    firsts = read_names(@first_names_path)
    lasts = read_names(@last_names_path)
    rng = Random.new(@seed)
    now = Time.current
    titles = TITLES.to_a
    countries = PROFILES.keys

    Array.new(@count) { |i| build_row(i + 1, firsts, lasts, titles, countries, rng, now) }
  end

  private

  def replace_all(rows)
    Employee.transaction do
      Employee.connection.execute("TRUNCATE employees RESTART IDENTITY")
      rows.each_slice(BATCH_SIZE) { |batch| Employee.insert_all(batch) }
    end
  end

  def build_row(index, firsts, lasts, titles, countries, rng, now)
    first = firsts.sample(random: rng)
    last = lasts.sample(random: rng)
    title, (department, low, high) = titles.sample(random: rng)
    country = countries.sample(random: rng)
    level, fx = PROFILES.fetch(country)
    local_salary = (rng.rand(low..high) * level * fx).round(-2)

    {
      full_name: "#{first} #{last}",
      job_title: title,
      department: department,
      country: country,
      currency: Employee::COUNTRIES.fetch(country)[:currency],
      salary_cents: [local_salary, 100].max * 100,
      email: "#{slug(first)}.#{slug(last)}.#{index}@example.com",
      hired_on: HIRE_START + rng.rand(0..HIRE_SPAN_DAYS),
      employment_type: pick_employment_type(rng.rand),
      status: rng.rand < 0.95 ? "active" : "terminated",
      created_at: now,
      updated_at: now
    }
  end

  def pick_employment_type(roll)
    if roll < 0.85 then "full_time"
    elsif roll < 0.93 then "part_time"
    else "contract"
    end
  end

  def slug(name)
    name.downcase.gsub(/[^a-z0-9]/, "")
  end

  def read_names(path)
    names = File.readlines(path, chomp: true).map(&:strip).reject(&:empty?)
    raise ArgumentError, "No names found in #{path}" if names.empty?

    names
  end
end

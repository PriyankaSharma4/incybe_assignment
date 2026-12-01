namespace :seed do
  desc "Compare naive create! against bulk insert_all (N=1000 by default). Destroys local data."
  task benchmark: :environment do
    abort "Refusing to run in production" if Rails.env.production?

    require "benchmark"
    n = ENV.fetch("N", 1000).to_i
    rows = EmployeeSeeder.new(count: n, io: StringIO.new).build_rows

    Employee.delete_all
    naive = Benchmark.realtime { rows.each { |r| Employee.create!(r) } }
    Employee.delete_all
    bulk = Benchmark.realtime { rows.each_slice(EmployeeSeeder::BATCH_SIZE) { |b| Employee.insert_all(b) } }
    Employee.delete_all

    puts format("naive create!: %.2fs for %d rows (%.0f rows/s)", naive, n, n / naive)
    puts format("bulk insert_all: %.2fs for %d rows (%.0f rows/s)", bulk, n, n / bulk)
    puts format("speed-up: %.0fx (extrapolated naive for 10k: %.0fs)", naive / bulk, naive * 10_000 / n)
  end
end

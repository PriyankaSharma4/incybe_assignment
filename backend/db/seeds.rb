# Usage: bin/rails db:seed            (skips if data exists)
#        FORCE=1 COUNT=10000 bin/rails db:seed
if Employee.exists? && ENV["FORCE"] != "1"
  puts "Employees already present (#{Employee.count}); skipping. Use FORCE=1 to reseed."
else
  EmployeeSeeder.call(count: ENV.fetch("COUNT", 10_000).to_i)
end

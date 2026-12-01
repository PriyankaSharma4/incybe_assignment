FactoryBot.define do
  factory :employee do
    sequence(:full_name) { |n| "Employee #{n}" }
    job_title { "Software Engineer" }
    country { "US" }
    salary { 100_000 }
    sequence(:email) { |n| "employee#{n}@example.com" }
    status { "active" }
    employment_type { "full_time" }
  end
end

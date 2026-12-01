require "rails_helper"

RSpec.describe Insights::Outliers do
  it "flags salaries far from their title average" do
    10.times { create(:employee, country: "US", job_title: "Engineer", salary: 100_000) }
    outlier = create(:employee, country: "US", job_title: "Engineer", salary: 1_000_000, full_name: "Big Earner")

    result = described_class.call(country: "US")

    expect(result.size).to eq(1)
    expect(result.first).to include(id: outlier.id, full_name: "Big Earner", salary: 1_000_000.0)
    expect(result.first[:z_score]).to be > 3
  end

  it "returns nothing when everyone is paid the same" do
    3.times { create(:employee, country: "US", salary: 100_000) }
    expect(described_class.call(country: "US")).to be_empty
  end
end

require "rails_helper"

RSpec.describe Insights::CountryStats do
  before do
    [100_000, 200_000, 300_000, 400_000].each { |s| create(:employee, country: "US", salary: s) }
    create(:employee, country: "US", salary: 9_000_000, status: "terminated")
    create(:employee, country: "IN", salary: 1_000_000)
  end

  it "computes exact statistics for active employees in one country" do
    expect(described_class.call(country: "US")).to eq(
      headcount: 4, min: 100_000.0, max: 400_000.0, average: 250_000.0,
      p25: 175_000.0, median: 250_000.0, p75: 325_000.0
    )
  end

  it "returns an empty result for a country without employees" do
    stats = described_class.call(country: "JP")
    expect(stats[:headcount]).to eq(0)
    expect(stats.values_at(:min, :max, :average, :median)).to all(be_nil)
  end
end

require "rails_helper"

RSpec.describe Insights::CountryOverview do
  it "lists countries by headcount with currency and average" do
    create_list(:employee, 2, country: "IN", salary: 1_000_000)
    create(:employee, country: "US", salary: 100_000)

    result = described_class.call
    expect(result.map { |r| r[:country] }).to eq(%w[IN US])
    expect(result.first).to include(name: "India", currency: "INR", headcount: 2, average: 1_000_000.0)
  end
end

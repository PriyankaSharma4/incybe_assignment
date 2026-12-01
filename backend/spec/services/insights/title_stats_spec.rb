require "rails_helper"

RSpec.describe Insights::TitleStats do
  before do
    create(:employee, country: "US", job_title: "Engineer", salary: 100_000)
    create(:employee, country: "US", job_title: "Engineer", salary: 200_000)
    create(:employee, country: "US", job_title: "Designer", salary: 150_000)
    create(:employee, country: "US", job_title: "Engineer", salary: 999_000, status: "terminated")
    create(:employee, country: "GB", job_title: "Engineer", salary: 70_000)
  end

  it "groups by title within the country, highest average first" do
    result = described_class.call(country: "US")
    expect(result.map { |r| r[:job_title] }).to eq(%w[Designer Engineer])
    engineer = result.last
    expect(engineer).to include(headcount: 2, average: 150_000.0, min: 100_000.0, max: 200_000.0)
  end

  it "can be narrowed to one job title" do
    result = described_class.call(country: "US", job_title: "Engineer")
    expect(result.size).to eq(1)
    expect(result.first[:average]).to eq(150_000.0)
  end
end

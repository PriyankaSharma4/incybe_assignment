require "rails_helper"

RSpec.describe "Insights API", type: :request do
  let(:json) { JSON.parse(response.body) }

  before do
    create(:employee, country: "US", job_title: "Engineer", salary: 100_000)
    create(:employee, country: "US", job_title: "Engineer", salary: 200_000)
    create(:employee, country: "US", job_title: "Designer", salary: 150_000)
  end

  it "returns country stats, title stats and outliers" do
    get "/api/v1/insights/country", params: { country: "us" }

    expect(response).to have_http_status(:ok)
    expect(json["currency"]).to eq("USD")
    expect(json["stats"]).to include("headcount" => 3, "min" => 100_000.0, "max" => 200_000.0, "average" => 150_000.0)
    expect(json["titles"].map { |t| t["job_title"] }).to contain_exactly("Engineer", "Designer")
    expect(json["outliers"]).to eq([])
  end

  it "rejects unknown countries" do
    get "/api/v1/insights/country", params: { country: "ZZ" }
    expect(response).to have_http_status(:unprocessable_entity)
  end

  it "returns an overview across countries" do
    get "/api/v1/insights/overview"
    expect(json["data"].first).to include("country" => "US", "headcount" => 3)
  end
end

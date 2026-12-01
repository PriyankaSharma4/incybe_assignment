require "rails_helper"

RSpec.describe "Employees API", type: :request do
  let(:json) { JSON.parse(response.body) }
  let(:valid) do
    { employee: { full_name: "Ada Lovelace", job_title: "Engineer", country: "GB", salary: 95_000.5,
                  department: "Engineering", email: "ada@example.com", hired_on: "2024-03-01" } }
  end

  describe "GET /api/v1/employees" do
    before do
      create(:employee, full_name: "Ada Lovelace", country: "GB")
      create(:employee, full_name: "Adam Smith", country: "US")
      create(:employee, full_name: "Grace Hopper", country: "US")
    end

    it "paginates and reports totals" do
      get "/api/v1/employees", params: { per_page: 2, page: 2 }
      expect(json["data"].size).to eq(1)
      expect(json["meta"]).to include("page" => 2, "per_page" => 2, "total" => 3, "total_pages" => 2)
    end

    it "searches by name" do
      get "/api/v1/employees", params: { q: "ada" }
      expect(json["data"].map { |e| e["full_name"] }).to eq(["Ada Lovelace", "Adam Smith"])
    end

    it "filters by country" do
      get "/api/v1/employees", params: { country: "US" }
      expect(json["meta"]["total"]).to eq(2)
    end

    it "caps per_page" do
      get "/api/v1/employees", params: { per_page: 5000 }
      expect(json["meta"]["per_page"]).to eq(100)
    end
  end

  describe "POST /api/v1/employees" do
    it "creates an employee" do
      expect { post "/api/v1/employees", params: valid, as: :json }.to change(Employee, :count).by(1)
      expect(response).to have_http_status(:created)
      expect(json).to include("full_name" => "Ada Lovelace", "currency" => "GBP", "salary" => 95_000.5)
    end

    it "returns field errors for invalid input" do
      post "/api/v1/employees", params: { employee: { full_name: "", salary: -1 } }, as: :json
      expect(response).to have_http_status(:unprocessable_entity)
      expect(json["errors"].keys).to include("full_name", "job_title", "country", "salary")
    end

    it "returns 400 without an employee payload" do
      post "/api/v1/employees", params: {}, as: :json
      expect(response).to have_http_status(:bad_request)
    end
  end

  describe "GET /api/v1/employees/:id" do
    it "returns the employee" do
      e = create(:employee)
      get "/api/v1/employees/#{e.id}"
      expect(json["id"]).to eq(e.id)
    end

    it "404s for unknown ids" do
      get "/api/v1/employees/0"
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "PATCH /api/v1/employees/:id" do
    let!(:employee) { create(:employee, salary: 50_000) }

    it "updates the employee" do
      patch "/api/v1/employees/#{employee.id}", params: { employee: { salary: 60_000 } }, as: :json
      expect(response).to have_http_status(:ok)
      expect(employee.reload.salary_cents).to eq(6_000_000)
    end

    it "rejects invalid updates" do
      patch "/api/v1/employees/#{employee.id}", params: { employee: { salary: 0 } }, as: :json
      expect(response).to have_http_status(:unprocessable_entity)
      expect(employee.reload.salary_cents).to eq(5_000_000)
    end
  end

  describe "DELETE /api/v1/employees/:id" do
    it "deletes the employee" do
      e = create(:employee)
      expect { delete "/api/v1/employees/#{e.id}" }.to change(Employee, :count).by(-1)
      expect(response).to have_http_status(:no_content)
    end
  end

  describe "GET /api/v1/meta" do
    it "returns reference data" do
      create(:employee, job_title: "Designer")
      get "/api/v1/meta"
      expect(json["countries"].map { |c| c["code"] }).to include("US", "IN")
      expect(json["job_titles"]).to eq(["Designer"])
    end
  end
end

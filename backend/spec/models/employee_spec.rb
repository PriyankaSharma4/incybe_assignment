require "rails_helper"

RSpec.describe Employee do
  subject(:employee) { build(:employee) }

  it { is_expected.to be_valid }

  describe "validations" do
    it "requires a full name and job title" do
      employee.assign_attributes(full_name: " ", job_title: "")
      expect(employee).not_to be_valid
      expect(employee.errors.attribute_names).to include(:full_name, :job_title)
    end

    it "rejects unknown countries" do
      employee.country = "ZZ"
      expect(employee).not_to be_valid
    end

    it "rejects non-positive or non-numeric salaries" do
      [0, -5, "abc", nil].each do |bad|
        employee.salary = bad
        expect(employee).not_to be_valid, "expected #{bad.inspect} to be invalid"
        expect(employee.errors[:salary]).to be_present
      end
    end

    it "enforces unique emails case-insensitively" do
      create(:employee, email: "ada@example.com")
      employee.email = "ADA@example.com"
      expect(employee).not_to be_valid
    end

    it "allows a blank email" do
      employee.email = ""
      expect(employee).to be_valid
      expect(employee.email).to be_nil
    end
  end

  describe "salary" do
    it "is stored as integer cents" do
      employee.salary = "95000.50"
      expect(employee.salary_cents).to eq(9_500_050)
      expect(employee.salary).to eq(95_000.5)
    end
  end

  describe "currency" do
    it "is derived from the country" do
      employee.assign_attributes(country: "IN", currency: "USD")
      employee.valid?
      expect(employee.currency).to eq("INR")
    end
  end

  describe ".search" do
    it "matches names case-insensitively and escapes wildcards" do
      create(:employee, full_name: "Ada Lovelace")
      create(:employee, full_name: "Grace Hopper")
      expect(described_class.search("lOVE").pluck(:full_name)).to eq(["Ada Lovelace"])
      expect(described_class.search("%")).to be_empty
      expect(described_class.search(nil).count).to eq(2)
    end
  end
end

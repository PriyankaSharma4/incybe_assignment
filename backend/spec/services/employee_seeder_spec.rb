require "rails_helper"
require "tmpdir"

RSpec.describe EmployeeSeeder do
  let(:dir) { Dir.mktmpdir }
  let(:firsts) { %w[Ada Grace Alan] }
  let(:lasts) { %w[Lovelace Hopper Turing] }

  before do
    File.write("#{dir}/first.txt", firsts.join("\n"))
    File.write("#{dir}/last.txt", lasts.join("\n"))
  end

  after { FileUtils.remove_entry(dir) }

  def seed(count: 200, seed: 1)
    described_class.call(
      count: count, seed: seed, io: StringIO.new,
      first_names_path: "#{dir}/first.txt", last_names_path: "#{dir}/last.txt"
    )
  end

  it "inserts the requested number of employees" do
    expect(seed(count: 200)).to eq(200)
    expect(Employee.count).to eq(200)
  end

  it "builds full names from the supplied files" do
    seed
    Employee.pluck(:full_name).each do |name|
      first, last = name.split(" ")
      expect(firsts).to include(first)
      expect(lasts).to include(last)
    end
  end

  it "produces records that pass model validations" do
    seed(count: 50)
    expect(Employee.all.map(&:valid?)).to all(be true)
  end

  it "is deterministic for a given seed" do
    seed(seed: 7)
    first_run = Employee.order(:id).pluck(:full_name, :country, :salary_cents)
    seed(seed: 7)
    expect(Employee.order(:id).pluck(:full_name, :country, :salary_cents)).to eq(first_run)
  end

  it "replaces existing data instead of appending" do
    create(:employee)
    seed(count: 10)
    expect(Employee.count).to eq(10)
  end

  it "fails loudly on an empty names file" do
    File.write("#{dir}/first.txt", "\n")
    expect { seed }.to raise_error(ArgumentError, /No names found/)
  end
end

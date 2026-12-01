class Employee < ApplicationRecord
  COUNTRIES = {
    "US" => { name: "United States", currency: "USD" },
    "IN" => { name: "India", currency: "INR" },
    "GB" => { name: "United Kingdom", currency: "GBP" },
    "DE" => { name: "Germany", currency: "EUR" },
    "FR" => { name: "France", currency: "EUR" },
    "CA" => { name: "Canada", currency: "CAD" },
    "AU" => { name: "Australia", currency: "AUD" },
    "SG" => { name: "Singapore", currency: "SGD" },
    "JP" => { name: "Japan", currency: "JPY" },
    "BR" => { name: "Brazil", currency: "BRL" }
  }.freeze
  STATUSES = %w[active terminated].freeze
  EMPLOYMENT_TYPES = %w[full_time part_time contract].freeze
  MAX_SALARY_CENTS = 10**13

  before_validation :normalize_fields, :assign_currency

  validates :full_name, :job_title, presence: true, length: { maximum: 120 }
  validates :country, inclusion: { in: COUNTRIES.keys }
  validates :status, inclusion: { in: STATUSES }
  validates :employment_type, inclusion: { in: EMPLOYMENT_TYPES }
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, uniqueness: true, allow_nil: true
  validate :salary_must_be_positive

  scope :active, -> { where(status: "active") }
  scope :search, lambda { |term|
    term.present? ? where("full_name ILIKE ?", "%#{Employee.sanitize_sql_like(term.strip)}%") : all
  }

  # The API speaks in major units (e.g. 95000.50); storage is integer cents.
  def salary
    salary_cents && salary_cents / 100.0
  end

  def salary=(value)
    self.salary_cents = value.blank? ? nil : (BigDecimal(value.to_s) * 100).round
  rescue ArgumentError
    self.salary_cents = nil
  end

  def as_api
    {
      id: id, full_name: full_name, job_title: job_title, country: country,
      currency: currency, salary: salary, department: department, email: email,
      hired_on: hired_on, employment_type: employment_type, status: status
    }
  end

  private

  def normalize_fields
    self.full_name = full_name&.strip
    self.job_title = job_title&.strip
    self.email = email.presence&.strip&.downcase
    self.department = department.presence&.strip
  end

  # Currency is derived from country so clients cannot create mismatches.
  def assign_currency
    self.currency = COUNTRIES.dig(country, :currency) if COUNTRIES.key?(country)
  end

  def salary_must_be_positive
    return if salary_cents.is_a?(Integer) && salary_cents.between?(1, MAX_SALARY_CENTS)

    errors.add(:salary, "must be a positive number")
  end
end

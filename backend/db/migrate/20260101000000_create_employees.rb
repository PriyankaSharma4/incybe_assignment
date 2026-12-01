class CreateEmployees < ActiveRecord::Migration[7.1]
  def change
    create_table :employees do |t|
      t.string :full_name, null: false
      t.string :job_title, null: false
      t.string :country, null: false # ISO 3166-1 alpha-2
      t.string :currency, null: false, default: "USD"
      t.bigint :salary_cents, null: false # integer minor units, never floats
      t.string :department
      t.string :email
      t.date :hired_on
      t.string :employment_type, null: false, default: "full_time"
      t.string :status, null: false, default: "active"
      t.timestamps
    end

    # Serves every insights query: filter by country (+ status), group by title.
    add_index :employees, %i[country status job_title]
    add_index :employees, :full_name
    add_index :employees, :email, unique: true, where: "email IS NOT NULL"
  end
end

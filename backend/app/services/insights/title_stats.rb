module Insights
  # Per job title statistics within a country, highest average first.
  class TitleStats
    def self.call(country:, job_title: nil)
      new(country, job_title).call
    end

    def initialize(country, job_title)
      @country = country
      @job_title = job_title
    end

    def call
      scope = Employee.active.where(country: @country)
      scope = scope.where(job_title: @job_title) if @job_title.present?

      scope.group(:job_title).pluck(:job_title, *Aggregates::EXPRESSIONS)
           .map { |title, *row| { job_title: title }.merge(Aggregates.build(row)) }
           .sort_by { |r| [-r[:average], r[:job_title]] }
    end
  end
end

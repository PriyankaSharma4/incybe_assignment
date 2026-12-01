const EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

export function validateEmployee(values) {
  const errors = {};
  if (!values.full_name?.trim()) errors.full_name = "Full name is required";
  if (!values.job_title?.trim()) errors.job_title = "Job title is required";
  if (!values.country) errors.country = "Country is required";

  const salary = Number(values.salary);
  if (values.salary === "" || values.salary == null || !Number.isFinite(salary) || salary <= 0) {
    errors.salary = "Salary must be a positive number";
  }
  if (values.email && !EMAIL.test(values.email)) errors.email = "Enter a valid email address";
  return errors;
}

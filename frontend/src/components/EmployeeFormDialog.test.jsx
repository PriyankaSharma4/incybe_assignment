import { render, screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import EmployeeFormDialog from "./EmployeeFormDialog";

const meta = {
  countries: [{ code: "GB", name: "United Kingdom", currency: "GBP" }],
  job_titles: ["Engineer"],
  employment_types: ["full_time", "part_time"],
  statuses: ["active", "terminated"],
};

describe("EmployeeFormDialog", () => {
  it("shows validation errors and does not submit an empty form", async () => {
    const onSave = vi.fn();
    render(<EmployeeFormDialog open meta={meta} onClose={() => {}} onSave={onSave} />);

    await userEvent.click(screen.getByRole("button", { name: /save/i }));

    expect(await screen.findByText(/full name is required/i)).toBeInTheDocument();
    expect(screen.getByText(/salary must be a positive number/i)).toBeInTheDocument();
    expect(onSave).not.toHaveBeenCalled();
  });

  it("submits the entered values", async () => {
    const onSave = vi.fn().mockResolvedValue();
    render(<EmployeeFormDialog open meta={meta} onClose={() => {}} onSave={onSave} />);

    await userEvent.type(screen.getByLabelText(/full name/i), "Ada Lovelace");
    await userEvent.type(screen.getByLabelText(/job title/i), "Engineer");
    await userEvent.selectOptions(screen.getByLabelText(/country/i), "GB");
    await userEvent.type(screen.getByLabelText(/salary/i), "95000");
    await userEvent.click(screen.getByRole("button", { name: /save/i }));

    expect(onSave).toHaveBeenCalledWith(
      expect.objectContaining({ full_name: "Ada Lovelace", job_title: "Engineer", country: "GB", salary: "95000" })
    );
  });

  it("shows server-side field errors", async () => {
    const error = Object.assign(new Error("invalid"), { errors: { email: ["has already been taken"] } });
    const onSave = vi.fn().mockRejectedValue(error);
    const employee = { id: 1, full_name: "Ada", job_title: "Engineer", country: "GB", salary: 1000, email: "a@b.co" };
    render(<EmployeeFormDialog open employee={employee} meta={meta} onClose={() => {}} onSave={onSave} />);

    await userEvent.click(screen.getByRole("button", { name: /save/i }));

    expect(await screen.findByText(/has already been taken/i)).toBeInTheDocument();
  });
});

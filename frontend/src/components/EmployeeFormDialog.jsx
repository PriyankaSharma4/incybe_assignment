import { useEffect, useState } from "react";
import {
  Alert, Button, Dialog, DialogActions, DialogContent, DialogTitle, Stack, TextField,
} from "@mui/material";
import { validateEmployee } from "../validation";

const EMPTY = {
  full_name: "", job_title: "", country: "", salary: "", department: "",
  email: "", hired_on: "", employment_type: "full_time", status: "active",
};

const toFormValues = (employee) =>
  Object.fromEntries(Object.keys(EMPTY).map((k) => [k, employee?.[k] ?? EMPTY[k]]));

const label = (s) => s.replace("_", " ").replace(/^\w/, (c) => c.toUpperCase());

export default function EmployeeFormDialog({ open, employee, meta, onClose, onSave }) {
  const [values, setValues] = useState(EMPTY);
  const [errors, setErrors] = useState({});
  const [formError, setFormError] = useState(null);
  const [saving, setSaving] = useState(false);

  useEffect(() => {
    if (open) {
      setValues(toFormValues(employee));
      setErrors({});
      setFormError(null);
    }
  }, [open, employee]);

  const submit = async () => {
    const found = validateEmployee(values);
    setErrors(found);
    if (Object.keys(found).length > 0) return;

    setSaving(true);
    setFormError(null);
    try {
      await onSave(values);
    } catch (e) {
      if (e.errors) {
        setErrors(Object.fromEntries(Object.entries(e.errors).map(([k, m]) => [k, m.join(", ")])));
      } else {
        setFormError(e.message);
      }
    } finally {
      setSaving(false);
    }
  };

  const field = (name, text, extra = {}) => (
    <TextField
      label={text}
      value={values[name]}
      onChange={(e) => setValues((v) => ({ ...v, [name]: e.target.value }))}
      error={Boolean(errors[name])}
      helperText={errors[name]}
      size="small"
      fullWidth
      {...extra}
    />
  );

  const select = (name, text, options) =>
    field(name, text, {
      select: true,
      SelectProps: { native: true },
      InputLabelProps: { shrink: true },
      children: [
        <option key="" value="" />,
        ...options.map(([value, name_]) => <option key={value} value={value}>{name_}</option>),
      ],
    });

  return (
    <Dialog open={open} onClose={onClose} fullWidth maxWidth="sm">
      <DialogTitle>{employee ? "Edit employee" : "Add employee"}</DialogTitle>
      <DialogContent>
        <Stack spacing={2} sx={{ mt: 1 }}>
          {formError && <Alert severity="error">{formError}</Alert>}
          {field("full_name", "Full name", { required: true })}
          {field("job_title", "Job title", { required: true, inputProps: { list: "job-titles" } })}
          <datalist id="job-titles">
            {meta.job_titles.map((t) => <option key={t} value={t} />)}
          </datalist>
          {select("country", "Country", meta.countries.map((c) => [c.code, `${c.name} (${c.currency})`]))}
          {field("salary", "Salary (annual, local currency)", { type: "number", required: true })}
          {field("department", "Department")}
          {field("email", "Email", { type: "email" })}
          {field("hired_on", "Hire date", { type: "date", InputLabelProps: { shrink: true } })}
          {select("employment_type", "Employment type", meta.employment_types.map((t) => [t, label(t)]))}
          {select("status", "Status", meta.statuses.map((s) => [s, label(s)]))}
        </Stack>
      </DialogContent>
      <DialogActions>
        <Button onClick={onClose}>Cancel</Button>
        <Button variant="contained" onClick={submit} disabled={saving}>Save</Button>
      </DialogActions>
    </Dialog>
  );
}

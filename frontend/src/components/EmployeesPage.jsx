import { useEffect, useState } from "react";
import {
  Alert, Box, Button, Chip, Dialog, DialogActions, DialogContent, DialogContentText, DialogTitle,
  LinearProgress, Paper, Stack, Table, TableBody, TableCell, TableContainer, TableHead,
  TablePagination, TableRow, TextField,
} from "@mui/material";
import { api } from "../api";
import { formatMoney } from "../format";
import EmployeeFormDialog from "./EmployeeFormDialog";

export default function EmployeesPage({ meta, onChanged }) {
  const [query, setQuery] = useState("");
  const [debouncedQuery, setDebouncedQuery] = useState("");
  const [country, setCountry] = useState("");
  const [page, setPage] = useState(0); // MUI pagination is zero-based
  const [perPage, setPerPage] = useState(25);
  const [result, setResult] = useState({ data: [], meta: { total: 0 } });
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState(null);
  const [reloadKey, setReloadKey] = useState(0);
  const [formOpen, setFormOpen] = useState(false);
  const [editing, setEditing] = useState(null);
  const [deleting, setDeleting] = useState(null);

  useEffect(() => {
    const t = setTimeout(() => setDebouncedQuery(query), 300);
    return () => clearTimeout(t);
  }, [query]);

  useEffect(() => {
    let cancelled = false;
    setLoading(true);
    api
      .listEmployees({ q: debouncedQuery, country, page: page + 1, per_page: perPage })
      .then((r) => { if (!cancelled) { setResult(r); setError(null); } })
      .catch((e) => { if (!cancelled) setError(e.message); })
      .finally(() => { if (!cancelled) setLoading(false); });
    return () => { cancelled = true; };
  }, [debouncedQuery, country, page, perPage, reloadKey]);

  const refresh = () => { setReloadKey((k) => k + 1); onChanged?.(); };

  const openForm = (employee = null) => { setEditing(employee); setFormOpen(true); };

  const handleSave = async (values) => {
    if (editing) await api.updateEmployee(editing.id, values);
    else await api.createEmployee(values);
    setFormOpen(false);
    refresh();
  };

  const confirmDelete = async () => {
    try {
      await api.deleteEmployee(deleting.id);
      setDeleting(null);
      refresh();
    } catch (e) {
      setError(e.message);
      setDeleting(null);
    }
  };

  return (
    <Box>
      <Stack direction={{ xs: "column", sm: "row" }} spacing={2} sx={{ mb: 2 }}>
        <TextField
          size="small" label="Search by name" value={query}
          onChange={(e) => { setQuery(e.target.value); setPage(0); }} sx={{ minWidth: 260 }}
        />
        <TextField
          size="small" select label="Country" value={country} sx={{ minWidth: 200 }}
          SelectProps={{ native: true }} InputLabelProps={{ shrink: true }}
          onChange={(e) => { setCountry(e.target.value); setPage(0); }}
        >
          <option value="">All countries</option>
          {meta.countries.map((c) => <option key={c.code} value={c.code}>{c.name}</option>)}
        </TextField>
        <Box sx={{ flexGrow: 1 }} />
        <Button variant="contained" onClick={() => openForm()}>Add employee</Button>
      </Stack>

      {error && <Alert severity="error" sx={{ mb: 2 }}>{error}</Alert>}

      <Paper>
        {loading && <LinearProgress />}
        <TableContainer>
          <Table size="small">
            <TableHead>
              <TableRow>
                <TableCell>Name</TableCell>
                <TableCell>Job title</TableCell>
                <TableCell>Department</TableCell>
                <TableCell>Country</TableCell>
                <TableCell align="right">Salary</TableCell>
                <TableCell>Status</TableCell>
                <TableCell align="right">Actions</TableCell>
              </TableRow>
            </TableHead>
            <TableBody>
              {result.data.map((e) => (
                <TableRow key={e.id} hover>
                  <TableCell>{e.full_name}</TableCell>
                  <TableCell>{e.job_title}</TableCell>
                  <TableCell>{e.department || "—"}</TableCell>
                  <TableCell>{e.country}</TableCell>
                  <TableCell align="right">{formatMoney(e.salary, e.currency)}</TableCell>
                  <TableCell>
                    <Chip size="small" label={e.status} color={e.status === "active" ? "success" : "default"} />
                  </TableCell>
                  <TableCell align="right">
                    <Button size="small" onClick={() => openForm(e)}>Edit</Button>
                    <Button size="small" color="error" onClick={() => setDeleting(e)}>Delete</Button>
                  </TableCell>
                </TableRow>
              ))}
              {!loading && result.data.length === 0 && (
                <TableRow><TableCell colSpan={7} align="center">No employees found</TableCell></TableRow>
              )}
            </TableBody>
          </Table>
        </TableContainer>
        <TablePagination
          component="div" count={result.meta.total} page={page} rowsPerPage={perPage}
          rowsPerPageOptions={[10, 25, 50, 100]}
          onPageChange={(_, p) => setPage(p)}
          onRowsPerPageChange={(e) => { setPerPage(Number(e.target.value)); setPage(0); }}
        />
      </Paper>

      <EmployeeFormDialog
        open={formOpen} employee={editing} meta={meta}
        onClose={() => setFormOpen(false)} onSave={handleSave}
      />

      <Dialog open={Boolean(deleting)} onClose={() => setDeleting(null)}>
        <DialogTitle>Delete employee?</DialogTitle>
        <DialogContent>
          <DialogContentText>
            This permanently removes {deleting?.full_name}. Consider setting their status to
            "terminated" instead if you want to keep a record.
          </DialogContentText>
        </DialogContent>
        <DialogActions>
          <Button onClick={() => setDeleting(null)}>Cancel</Button>
          <Button color="error" onClick={confirmDelete}>Delete</Button>
        </DialogActions>
      </Dialog>
    </Box>
  );
}

import { useEffect, useState } from "react";
import {
  Alert, Box, LinearProgress, Paper, Stack, Table, TableBody, TableCell, TableContainer,
  TableHead, TableRow, TextField, Typography,
} from "@mui/material";
import { Bar, BarChart, CartesianGrid, ResponsiveContainer, Tooltip, XAxis, YAxis } from "recharts";
import { api } from "../api";
import { formatMoney } from "../format";
import StatCard from "./StatCard";

export default function InsightsPage({ meta }) {
  const [country, setCountry] = useState("US");
  const [title, setTitle] = useState("");
  const [data, setData] = useState(null);
  const [overview, setOverview] = useState([]);
  const [error, setError] = useState(null);

  useEffect(() => {
    api.insightsOverview().then((r) => setOverview(r.data)).catch((e) => setError(e.message));
  }, []);

  useEffect(() => {
    let cancelled = false;
    setData(null);
    setTitle("");
    api
      .insightsCountry(country)
      .then((r) => { if (!cancelled) { setData(r); setError(null); } })
      .catch((e) => { if (!cancelled) setError(e.message); });
    return () => { cancelled = true; };
  }, [country]);

  const money = (v) => formatMoney(v, data?.currency);
  const selectedTitle = data?.titles.find((t) => t.job_title === title);

  return (
    <Box>
      <Stack direction={{ xs: "column", sm: "row" }} spacing={2} sx={{ mb: 3 }}>
        <TextField
          size="small" select label="Country" value={country} sx={{ minWidth: 220 }}
          SelectProps={{ native: true }} InputLabelProps={{ shrink: true }}
          onChange={(e) => setCountry(e.target.value)}
        >
          {meta.countries.map((c) => <option key={c.code} value={c.code}>{c.name} ({c.currency})</option>)}
        </TextField>
        <TextField
          size="small" select label="Job title (optional)" value={title} sx={{ minWidth: 260 }}
          SelectProps={{ native: true }} InputLabelProps={{ shrink: true }} disabled={!data}
          onChange={(e) => setTitle(e.target.value)}
        >
          <option value="">All titles</option>
          {data?.titles.map((t) => <option key={t.job_title} value={t.job_title}>{t.job_title}</option>)}
        </TextField>
      </Stack>

      {error && <Alert severity="error" sx={{ mb: 2 }}>{error}</Alert>}
      {!data && !error && <LinearProgress />}

      {data && data.stats.headcount === 0 && <Alert severity="info">No active employees in this country.</Alert>}

      {data && data.stats.headcount > 0 && (
        <>
          <Typography variant="h6" gutterBottom>
            {country} · all active employees ({data.stats.headcount.toLocaleString()})
          </Typography>
          <Stack direction="row" flexWrap="wrap" gap={2} sx={{ mb: 3 }}>
            <StatCard label="Minimum" value={money(data.stats.min)} />
            <StatCard label="Average" value={money(data.stats.average)} />
            <StatCard label="Median" value={money(data.stats.median)} hint="Less skewed by outliers" />
            <StatCard label="Maximum" value={money(data.stats.max)} />
            <StatCard label="Typical range" value={`${money(data.stats.p25)} – ${money(data.stats.p75)}`} hint="25th to 75th percentile" />
          </Stack>

          {selectedTitle && (
            <Paper sx={{ p: 2, mb: 3 }}>
              <Typography variant="subtitle1" gutterBottom>
                {selectedTitle.job_title} in {country}
              </Typography>
              <Stack direction="row" flexWrap="wrap" gap={2}>
                <StatCard label="Average" value={money(selectedTitle.average)} />
                <StatCard label="Median" value={money(selectedTitle.median)} />
                <StatCard label="Range" value={`${money(selectedTitle.min)} – ${money(selectedTitle.max)}`} />
                <StatCard label="Headcount" value={selectedTitle.headcount} />
              </Stack>
            </Paper>
          )}

          <Paper sx={{ p: 2, mb: 3 }}>
            <Typography variant="subtitle1" gutterBottom>Average salary by job title (top 10)</Typography>
            <Box sx={{ height: 320 }}>
              <ResponsiveContainer>
                <BarChart data={data.titles.slice(0, 10).map((t) => ({ name: t.job_title, average: t.average }))}>
                  <CartesianGrid strokeDasharray="3 3" />
                  <XAxis dataKey="name" interval={0} angle={-25} textAnchor="end" height={90} tick={{ fontSize: 12 }} />
                  <YAxis tickFormatter={(v) => money(v)} width={90} />
                  <Tooltip formatter={(v) => money(v)} />
                  <Bar dataKey="average" fill="#1976d2" />
                </BarChart>
              </ResponsiveContainer>
            </Box>
          </Paper>

          <Typography variant="subtitle1" gutterBottom>By job title</Typography>
          <TableContainer component={Paper} sx={{ mb: 3 }}>
            <Table size="small">
              <TableHead>
                <TableRow>
                  <TableCell>Job title</TableCell>
                  <TableCell align="right">Headcount</TableCell>
                  <TableCell align="right">Min</TableCell>
                  <TableCell align="right">Average</TableCell>
                  <TableCell align="right">Median</TableCell>
                  <TableCell align="right">Max</TableCell>
                </TableRow>
              </TableHead>
              <TableBody>
                {data.titles.map((t) => (
                  <TableRow key={t.job_title} selected={t.job_title === title} hover onClick={() => setTitle(t.job_title)} sx={{ cursor: "pointer" }}>
                    <TableCell>{t.job_title}</TableCell>
                    <TableCell align="right">{t.headcount}</TableCell>
                    <TableCell align="right">{money(t.min)}</TableCell>
                    <TableCell align="right">{money(t.average)}</TableCell>
                    <TableCell align="right">{money(t.median)}</TableCell>
                    <TableCell align="right">{money(t.max)}</TableCell>
                  </TableRow>
                ))}
              </TableBody>
            </Table>
          </TableContainer>

          <Typography variant="subtitle1" gutterBottom>
            Pay outliers (more than 2 standard deviations from the title average)
          </Typography>
          <TableContainer component={Paper} sx={{ mb: 3 }}>
            <Table size="small">
              <TableHead>
                <TableRow>
                  <TableCell>Name</TableCell>
                  <TableCell>Job title</TableCell>
                  <TableCell align="right">Salary</TableCell>
                  <TableCell align="right">Title average</TableCell>
                  <TableCell align="right">Z-score</TableCell>
                </TableRow>
              </TableHead>
              <TableBody>
                {data.outliers.map((o) => (
                  <TableRow key={o.id}>
                    <TableCell>{o.full_name}</TableCell>
                    <TableCell>{o.job_title}</TableCell>
                    <TableCell align="right">{money(o.salary)}</TableCell>
                    <TableCell align="right">{money(o.title_average)}</TableCell>
                    <TableCell align="right">{o.z_score}</TableCell>
                  </TableRow>
                ))}
                {data.outliers.length === 0 && (
                  <TableRow><TableCell colSpan={5} align="center">No outliers found</TableCell></TableRow>
                )}
              </TableBody>
            </Table>
          </TableContainer>
        </>
      )}

      {overview.length > 0 && (
        <>
          <Typography variant="subtitle1" gutterBottom>All countries (local currency, not comparable across rows)</Typography>
          <TableContainer component={Paper}>
            <Table size="small">
              <TableHead>
                <TableRow>
                  <TableCell>Country</TableCell>
                  <TableCell align="right">Headcount</TableCell>
                  <TableCell align="right">Average</TableCell>
                  <TableCell align="right">Median</TableCell>
                </TableRow>
              </TableHead>
              <TableBody>
                {overview.map((r) => (
                  <TableRow key={r.country} hover selected={r.country === country} onClick={() => setCountry(r.country)} sx={{ cursor: "pointer" }}>
                    <TableCell>{r.name} ({r.currency})</TableCell>
                    <TableCell align="right">{r.headcount.toLocaleString()}</TableCell>
                    <TableCell align="right">{formatMoney(r.average, r.currency)}</TableCell>
                    <TableCell align="right">{formatMoney(r.median, r.currency)}</TableCell>
                  </TableRow>
                ))}
              </TableBody>
            </Table>
          </TableContainer>
        </>
      )}
    </Box>
  );
}

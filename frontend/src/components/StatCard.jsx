import { Paper, Typography } from "@mui/material";

export default function StatCard({ label, value, hint }) {
  return (
    <Paper sx={{ p: 2, minWidth: 160, flex: "1 1 160px" }}>
      <Typography variant="overline" color="text.secondary">{label}</Typography>
      <Typography variant="h5">{value}</Typography>
      {hint && <Typography variant="caption" color="text.secondary">{hint}</Typography>}
    </Paper>
  );
}

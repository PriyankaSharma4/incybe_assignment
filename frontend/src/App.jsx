import { useCallback, useEffect, useState } from "react";
import { AppBar, Alert, Container, Tab, Tabs, Toolbar, Typography } from "@mui/material";
import { api } from "./api";
import EmployeesPage from "./components/EmployeesPage";
import InsightsPage from "./components/InsightsPage";

const EMPTY_META = { countries: [], job_titles: [], employment_types: [], statuses: [] };

export default function App() {
  const [tab, setTab] = useState(0);
  const [meta, setMeta] = useState(EMPTY_META);
  const [error, setError] = useState(null);

  const loadMeta = useCallback(() => {
    api.meta().then(setMeta).catch((e) => setError(e.message));
  }, []);

  useEffect(loadMeta, [loadMeta]);

  return (
    <>
      <AppBar position="static" color="primary">
        <Toolbar>
          <Typography variant="h6" sx={{ flexGrow: 1 }}>
            Salary Manager
          </Typography>
        </Toolbar>
        <Tabs value={tab} onChange={(_, v) => setTab(v)} textColor="inherit" indicatorColor="secondary">
          <Tab label="Employees" />
          <Tab label="Salary insights" />
        </Tabs>
      </AppBar>
      <Container maxWidth="xl" sx={{ py: 3 }}>
        {error && <Alert severity="error" sx={{ mb: 2 }}>{error}</Alert>}
        {tab === 0 ? <EmployeesPage meta={meta} onChanged={loadMeta} /> : <InsightsPage meta={meta} />}
      </Container>
    </>
  );
}

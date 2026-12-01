# Product framing

**Persona:** HR Manager who must keep employee records accurate and answer "are we paying fairly?".

**Employee data captured:** full name, job title, country, salary (+ currency), department, email,
hire date, employment type, status (active/terminated).
Terminated staff are retained (soft state) and excluded from insights so history is not lost and
statistics reflect the current workforce.

**Insights**
- Required: min / max / average salary per country; average salary per job title in a country.
- Added for decision-making: median and P25–P75 range (averages mislead with outliers), headcount,
  per-title min/max/median, pay outliers (> 2 standard deviations from the title mean), and a
  country overview.

**Deliberately out of scope:** authentication/roles, audit log, bonuses/equity, FX conversion,
bulk import UI. All would be next steps for a production HRIS.

**Key decision:** salaries stay in local currency, so cross-country statistics are never mixed.
Every insight is scoped by country; the overview table labels amounts as non-comparable.

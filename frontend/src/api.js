const BASE = "/api/v1";

async function request(path, options = {}) {
  const res = await fetch(BASE + path, {
    headers: { "Content-Type": "application/json" },
    ...options,
  });
  if (res.status === 204) return null;
  const body = await res.json().catch(() => null);
  if (!res.ok) {
    const error = new Error(body?.error || `Request failed (${res.status})`);
    error.status = res.status;
    error.errors = body?.errors;
    throw error;
  }
  return body;
}

function toQuery(params) {
  const search = new URLSearchParams();
  Object.entries(params).forEach(([k, v]) => {
    if (v !== "" && v !== null && v !== undefined) search.set(k, v);
  });
  return search.toString();
}

export const api = {
  meta: () => request("/meta"),
  listEmployees: (params) => request(`/employees?${toQuery(params)}`),
  createEmployee: (employee) =>
    request("/employees", { method: "POST", body: JSON.stringify({ employee }) }),
  updateEmployee: (id, employee) =>
    request(`/employees/${id}`, { method: "PATCH", body: JSON.stringify({ employee }) }),
  deleteEmployee: (id) => request(`/employees/${id}`, { method: "DELETE" }),
  insightsOverview: () => request("/insights/overview"),
  insightsCountry: (country) => request(`/insights/country?${toQuery({ country })}`),
};

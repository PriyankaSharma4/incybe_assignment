import { validateEmployee } from "./validation";

const valid = { full_name: "Ada Lovelace", job_title: "Engineer", country: "GB", salary: "95000", email: "" };

describe("validateEmployee", () => {
  it("accepts a valid employee", () => {
    expect(validateEmployee(valid)).toEqual({});
  });

  it("requires name, title and country", () => {
    const errors = validateEmployee({ ...valid, full_name: " ", job_title: "", country: "" });
    expect(Object.keys(errors)).toEqual(["full_name", "job_title", "country"]);
  });

  it.each(["", "0", "-5", "abc"])("rejects salary %j", (salary) => {
    expect(validateEmployee({ ...valid, salary }).salary).toBeDefined();
  });

  it("validates email format only when provided", () => {
    expect(validateEmployee({ ...valid, email: "nope" }).email).toBeDefined();
    expect(validateEmployee({ ...valid, email: "ada@example.com" }).email).toBeUndefined();
  });
});

import { formatMoney } from "./format";

describe("formatMoney", () => {
  it("formats whole currency amounts", () => {
    expect(formatMoney(95000, "USD")).toBe("$95,000");
  });

  it("shows a dash for missing values", () => {
    expect(formatMoney(null)).toBe("—");
    expect(formatMoney(undefined)).toBe("—");
  });
});

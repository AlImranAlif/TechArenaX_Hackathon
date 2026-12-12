import { describe, expect, it } from "vitest";
import { healthResponseSchema } from "./health";

describe("healthResponseSchema", () => {
  it("accepts a healthy API response", () => {
    expect(
      healthResponseSchema.parse({ status: "ok", database: "connected" }),
    ).toEqual({ status: "ok", database: "connected" });
  });

  it("rejects a response that could imply an unavailable database is healthy", () => {
    expect(
      healthResponseSchema.safeParse({ status: "ok", database: "unknown" })
        .success,
    ).toBe(false);
  });
});

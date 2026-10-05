import { test, expect, vi } from "vitest";
import { api } from "../src/api";

test("checkHealth trả false khi không kết nối được", async () => {
  vi.stubGlobal("fetch", vi.fn().mockRejectedValue(new Error("network")));
  expect(await api.checkHealth("http://localhost:1")).toBe(false);
});
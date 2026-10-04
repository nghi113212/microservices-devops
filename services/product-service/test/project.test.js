import fs from "node:fs";

const pkg = JSON.parse(fs.readFileSync("package.json", "utf8"));
const server = fs.readFileSync("server.js", "utf8");

test("server.js có route health đúng tên service", () => {
  expect(server).toContain('"/api/health"');
  expect(server).toContain(`service: "${pkg.name}"`);
});
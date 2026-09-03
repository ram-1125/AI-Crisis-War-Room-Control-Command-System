const { defineConfig } = require("@playwright/test");

module.exports = defineConfig({
  testDir: "./tests",
  outputDir: ".artifacts/playwright-results",
  reporter: "line",
  workers: 1,
  use: {
    baseURL: process.env.WAR_ROOM_URL || "http://127.0.0.1:8001",
    browserName: "chromium",
    headless: true,
  },
});

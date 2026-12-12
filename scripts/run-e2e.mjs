import { spawn, spawnSync } from "node:child_process";
import { once } from "node:events";
import { setTimeout as delay } from "node:timers/promises";
import { resolve } from "node:path";
import process from "node:process";

const root = process.cwd();
const webDirectory = resolve(root, "apps/web");
const nextCli = resolve(webDirectory, "node_modules/next/dist/bin/next");
const playwrightCli = resolve(root, "node_modules/@playwright/test/cli.js");
const serverUrl = "http://127.0.0.1:3000";

const server = spawn(
  process.execPath,
  [nextCli, "start", "--hostname", "127.0.0.1", "--port", "3000"],
  {
    cwd: webDirectory,
    env: process.env,
    stdio: "inherit",
    windowsHide: true,
    detached: process.platform !== "win32",
  },
);

async function waitForServer() {
  const deadline = Date.now() + 60_000;

  while (Date.now() < deadline) {
    if (server.exitCode !== null) {
      throw new Error(`Next.js server exited with code ${server.exitCode}.`);
    }

    try {
      const response = await fetch(serverUrl, {
        signal: AbortSignal.timeout(1_500),
      });
      if (response.ok) return;
    } catch {
      // The server is still starting; retry until the bounded deadline.
    }

    await delay(500);
  }

  throw new Error("Next.js server did not become ready within 60 seconds.");
}

async function stopServer() {
  if (server.exitCode !== null || server.killed) return;

  if (process.platform === "win32") {
    const result = spawnSync(
      "taskkill",
      ["/PID", String(server.pid), "/T", "/F"],
      {
        stdio: "ignore",
        windowsHide: true,
        timeout: 10_000,
      },
    );
    if (result.error || result.status !== 0) server.kill("SIGTERM");
  } else if (server.pid) {
    try {
      process.kill(-server.pid, "SIGTERM");
    } catch {
      // The process group may already have exited.
    }
  }

  await Promise.race([once(server, "exit"), delay(5_000)]);
}

let testExitCode = 1;

try {
  await waitForServer();
  const tests = spawn(process.execPath, [playwrightCli, "test"], {
    cwd: root,
    env: process.env,
    stdio: "inherit",
    windowsHide: true,
  });
  const [code] = await once(tests, "exit");
  testExitCode = typeof code === "number" ? code : 1;
} catch (error) {
  console.error(error);
} finally {
  await stopServer();
}

process.exit(testExitCode);

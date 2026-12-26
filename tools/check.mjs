import { preview } from "vite";
const server = await preview({ preview: { host: "127.0.0.1", port: 4197 } });
import { chromium } from "playwright-core";
const browser = await chromium.launch({ channel: "msedge", headless: true });
try {
  const page = await browser.newPage({
    viewport: { width: 1280, height: 800 },
  });
  page.on("pageerror", (e) => console.log(e.message));
  page.on("console", (m) => {
    if (m.type() === "error") console.log(m.text());
  });
  await page.goto(server.resolvedUrls.local[0]);
  const wait = (ms) => page.waitForTimeout(ms),
    info = async () =>
      console.log(await page.locator("pre").textContent({ timeout: 3000 }));
  await page.locator("aside").waitFor();
  await wait(800);
  await page.screenshot({ path: "docs/yard.png" });
  await page.keyboard.press("F3");
  await wait(250);
  await info();
  await page.keyboard.down("w");
  await wait(850);
  await info();
  await wait(400);
  await info();
  await page.keyboard.up("w");
  await page.reload();
  await page.locator("aside").waitFor();
  await wait(500);
  await page.keyboard.press("F3");
  await page.locator("pre").waitFor({ timeout: 4000 });
  await page.keyboard.down("d");
  await wait(430);
  await info();
  await wait(530);
  await info();
  await page.keyboard.up("d");
  await page.mouse.wheel(0, -120);
  await wait(400);
  await page.mouse.click(300, 520);
  await wait(300);
  await info();
  await page.keyboard.press("g");
  await wait(300);
  await page.screenshot({ path: "tmp/debug.png" });
  await wait(3100);
  await info();
  await page.keyboard.press("Space");
  await page.keyboard.press("Escape");
} finally {
  await browser.close();
  server.httpServer.close();
}


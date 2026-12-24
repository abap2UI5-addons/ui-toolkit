import {chromium} from "playwright";
import {serve} from "./serve.mjs";
import assert from "node:assert/strict";


const server = process.env.DEMO_URL ? null : await serve(0);
const url = process.env.DEMO_URL || "http://127.0.0.1:" + server.address().port + "/ui-toolkit/";
let browser, page;
try {
  browser = await chromium.launch();
  page = await browser.newPage({viewport: {width: 1600, height: 1000}});
  page.setDefaultTimeout(20000);
  const failures = [];
  page.on("pageerror", error => failures.push(error.message));
  page.on("console", msg => {
    if (msg.type() === "error") console.error(msg.text().slice(0, 400));
  });
  page.on("request", req => {
    if (req.method() === "POST") failures.push("Unexpected network POST " + req.url());
  });
  const click = name => page.getByRole("button", {name, exact: true}).first().click();
  const visible = text => page.getByText(text, {exact: true}).filter({visible:true}).first().waitFor({timeout: 20000});
  await page.goto(url, {waitUntil: "domcontentloaded"});
  await visible("Value Help");
  await page.getByText("To Confirm", {exact:true}).first().click();
  await click("Open Popup...");
  await visible("this is a question");
  await page.goto(url, {waitUntil: "domcontentloaded"});
  await page.getByText("Customer directory", {exact:true}).first().click();
  await visible("Create");
  const id = page.getByPlaceholder("Customer ID");
  const name = page.getByPlaceholder("Name", {exact:true});
  await id.fill("2000");
  await name.fill("Test workshop");
  await click("Create");
  await visible("Test workshop");
  await page.getByRole("button", {name:/back/i}).first().click();
  await page.getByText("Customer directory", {exact:true}).first().click();
  await page.getByText("Test workshop", {exact:true}).first().click();
  await page.waitForFunction(() => document.querySelector('input[placeholder="Customer ID"]')?.value === "2000");
  await name.fill("Updated workshop");
  await click("Save");
  await page.getByText("Updated workshop", {exact:true}).first().click();
  await page.waitForFunction(() => document.querySelector('input[placeholder="Customer ID"]')?.value === "2000");
  await click("Delete");
  await page.getByText("Updated workshop", {exact:true}).waitFor({state:"detached"});
  await visible("Create");
  assert.deepEqual(failures, []);
  console.log(url, "browser demo passed");
} catch (error) {
  console.error(await page?.locator("body").innerText({timeout: 3000}).catch(() => ""));
  throw error;
} finally {
  await browser?.close();
  server?.close();
}

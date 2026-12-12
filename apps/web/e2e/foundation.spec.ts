import { expect, test } from "@playwright/test";

test("foundation page identifies the product without implying live measurements", async ({
  page,
}) => {
  await page.goto("/");

  await expect(
    page.getByRole("heading", { name: "Plan work around the heat." }),
  ).toBeVisible();
  await expect(
    page.getByText(
      "No live measurements are connected in this foundation build.",
    ),
  ).toBeVisible();
  await expect(
    page.getByRole("link", { name: "Skip to main content" }),
  ).toHaveAttribute("href", "#main-content");
});

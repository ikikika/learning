import { test, expect } from '@playwright/test'

test('login and open the product board', async ({ page }) => {
  await page.goto('/')
  await expect(page.getByRole('heading', { name: 'Welcome back' })).toBeVisible()
  await page.getByRole('button', { name: 'Sign in' }).click()
  await expect(page.getByRole('heading', { name: 'Dashboard' })).toBeVisible()
  await page.getByRole('link', { name: 'Boards' }).click()
  await expect(page.getByRole('heading', { name: 'My boards' })).toBeVisible()
  await page.getByText('Product Launch').click()
  await expect(page.getByRole('heading', { name: 'Product Launch' })).toBeVisible()
})

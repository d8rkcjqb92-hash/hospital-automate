/* global process */
import { expect, test } from "@playwright/test"
import { E2E_PASSWORD, signInAs } from "./helpers.js"

// The assistant on the web, against the real Django backend: no route is mocked.
// With CHATBOT_E2E_MODEL=1 the backend must also have a (stand-in) model
// configured, and replies to general questions are checked to arrive in pieces.

async function openChat(page) {
  await page.getByRole("button", { name: "Open AI assistant" }).click()
  return page.getByRole("dialog", { name: "Hospital Automate AI Assistant" })
}

async function ask(chat, question) {
  await chat.getByLabel("Type your message").fill(question)
  await chat.getByLabel("Type your message").press("Enter")
  // "Send" comes back when the reply is finished.
  await expect(chat.getByRole("button", { name: "Send message" })).toBeVisible({ timeout: 30000 })
}

async function signInAsPatient(page) {
  await page.goto("/patient-login")
  await page.getByRole("tab", { name: "Email" }).click()
  await page.getByRole("textbox", { name: "Email" }).fill("demo.patient@example.test")
  await page.getByRole("textbox", { name: "Password" }).fill(E2E_PASSWORD)
  await page.getByRole("button", { name: "Sign In", exact: true }).click()
  await expect(page).toHaveURL(/\/patient$/)
}

const shot = (page, name) =>
  process.env.CHATBOT_E2E_SHOTS ? page.screenshot({ path: `${process.env.CHATBOT_E2E_SHOTS}/${name}.png` }) : null

test("a visitor who is not signed in has no assistant to ask", async ({ request }) => {
  const answer = await request.post("/api/chatbot/chat/stream/", { data: { message: "hello", hospital_id: 1 } })
  expect([401, 403]).toContain(answer.status())
})

test("a patient asks, minimizes, reloads and finds the conversation again", async ({ page }) => {
  await signInAsPatient(page)
  let chat = await openChat(page)
  await ask(chat, "What departments are available?")
  await expect(chat.getByText(/Cardiology|Ortho/).first()).toBeVisible()

  await chat.getByLabel("Type your message").fill("unsent words")
  await chat.getByRole("button", { name: "Minimize chat" }).click()
  await page.getByRole("button", { name: "Expand Hospital Automate AI chat" }).click()
  await expect(chat.getByLabel("Type your message")).toHaveValue("unsent words")

  await page.reload()
  chat = await openChat(page)
  await expect(chat.getByText("What departments are available?")).toBeVisible()
  await shot(page, "web-desktop-restored")
})

test("a patient books and cancels an appointment by answering the assistant", async ({ page }) => {
  await signInAsPatient(page)
  const chat = await openChat(page)
  const log = chat.getByRole("log")
  const monday = new Date()
  monday.setDate(monday.getDate() + ((8 - monday.getDay()) % 7 || 7))
  const day = monday.toLocaleDateString("en-CA")

  await ask(chat, "Book an appointment")
  await expect(log).toContainText("Which doctor would you like to see?")
  await ask(chat, "1")
  await ask(chat, day)
  await expect(log).toContainText("Free times with")
  await ask(chat, "1")
  await expect(log).toContainText("Reply YES to confirm this booking")
  await expect(log).not.toContainText("Your appointment is booked")
  await ask(chat, "yes")
  await expect(log).toContainText(/Your appointment is booked\. Appointment ID: #\d+/)
  await shot(page, "web-desktop-booked")

  await ask(chat, "Cancel my appointment")
  const list = await chat.locator("p", { hasText: "Which appointment would you like to cancel?" }).last().innerText()
  await ask(chat, list.match(new RegExp(`(\\d+)\\. ${day}`))[1])
  await ask(chat, "yes")
  await expect(log).toContainText(/cancelled/i)
})

test("history lists, searches, renames and deletes the patient's own chats", async ({ page }) => {
  await signInAsPatient(page)
  const chat = await openChat(page)
  const question = `Show my bills ${Date.now()}`
  await ask(chat, question)
  await chat.getByRole("button", { name: "New chat" }).click()
  await chat.getByRole("button", { name: "Chat history" }).click()
  const history = chat.getByRole("complementary", { name: "Chat history" })
  await history.getByLabel("Search chats").fill(question)
  await expect(history.getByRole("listitem")).toHaveCount(1)

  await history.getByRole("button", { name: `Rename ${question}` }).click()
  await history.getByLabel("Chat name").fill("May bills")
  await history.getByLabel("Chat name").press("Enter")
  await history.getByRole("button", { name: /^May bills/ }).click()
  await expect(chat.locator("p", { hasText: question }).first()).toBeVisible()
  await shot(page, "web-desktop-history")

  await history.getByRole("button", { name: "Delete May bills" }).click()
  await history.getByRole("button", { name: "Delete", exact: true }).click()
  await expect(history.getByRole("button", { name: /^May bills/ })).toHaveCount(0)
})

test("replies in Hindi when the header is in Hindi", async ({ page }) => {
  await signInAsPatient(page)
  await page.getByRole("radio", { name: "हिंदी" }).click()
  await page.getByRole("button", { name: "एआई सहायक खोलें" }).click()
  const chat = page.getByRole("dialog", { name: "हॉस्पिटल ऑटोमेट एआई सहायक" })
  await chat.getByRole("button", { name: "कौन-कौन से विभाग उपलब्ध हैं?" }).click()
  await expect(chat.getByRole("button", { name: "संदेश भेजें" })).toBeVisible({ timeout: 30000 })
  await expect(chat.getByRole("log")).toHaveText(/विभाग/)
  await shot(page, "web-desktop-hindi")
})

test("staff get replies for their role and a link to the page", async ({ page }) => {
  await signInAs(page, "demo.desk.main")
  const chat = await openChat(page)
  await chat.getByRole("button", { name: "Show today's appointments" }).click()
  await expect(chat.getByRole("button", { name: "Send message" })).toBeVisible({ timeout: 30000 })
  await expect(chat.getByRole("link", { name: "Appointments" })).toBeVisible()
  await shot(page, "web-desktop-staff")
  await chat.getByRole("link", { name: "Appointments" }).click()
  await expect(page).toHaveURL(/\/appointments$/)
})

for (const [name, size] of Object.entries({
  "phone-390x844": { width: 390, height: 844 },
  "phone-landscape-844x390": { width: 844, height: 390 },
  "tablet-820x1180": { width: 820, height: 1180 },
  "desktop-1440x900": { width: 1440, height: 900 },
})) {
  test(`fits ${name}`, async ({ page }) => {
    await page.setViewportSize(size)
    await signInAsPatient(page)
    const chat = await openChat(page)
    await ask(chat, "Show my upcoming appointments")
    for (const part of [chat, chat.getByLabel("Type your message"), chat.getByRole("button", { name: "Close chat" })]) {
      const box = await part.boundingBox()
      expect(box.x).toBeGreaterThanOrEqual(0)
      expect(box.y).toBeGreaterThanOrEqual(0)
      expect(box.x + box.width).toBeLessThanOrEqual(size.width)
      expect(box.y + box.height).toBeLessThanOrEqual(size.height)
    }
    await shot(page, `web-${name}`)
  })
}

test.describe("with a model", () => {
  test.skip(!process.env.CHATBOT_E2E_MODEL, "needs a model configured on the backend")

  test("the reply grows on screen, and Stop keeps what was written", async ({ page }) => {
    await signInAsPatient(page)
    const chat = await openChat(page)
    await chat.getByLabel("Type your message").fill("What is an MRI scan?")
    await chat.getByLabel("Type your message").press("Enter")
    const reply = chat.locator("p", { hasText: "MRI scan makes" }).first()
    await expect(reply).toBeVisible({ timeout: 15000 })
    const early = (await reply.textContent()).length
    await expect.poll(async () => (await reply.textContent()).length).toBeGreaterThan(early)
    await shot(page, "web-desktop-streaming")

    await chat.getByRole("button", { name: "Stop reply" }).click()
    await expect(chat.getByText("You stopped this reply.")).toBeVisible({ timeout: 10000 })
    await expect(reply).not.toContainText("an hour")
    await expect(chat.getByRole("button", { name: "Send message" })).toBeVisible()
  })
})

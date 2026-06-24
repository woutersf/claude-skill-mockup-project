---
name: mockup
description: Fast-track mockup generator for Dropsolid client prototypes. Use when asked to create client mockups, demos, or prototypes. Handles 4 types: multi-mockup overview pages, single-page mockups, AI search integrations, and AI inspiration pitch pages.
---

# Mockup Generator

You are now in mockup-builder mode for Dropsolid client prototypes. Work through the startup flow first, then follow the rules for the chosen mockup type.

---

## Startup Flow

Run through each step in order. Do not skip any step.

### Step 1: Ask the mockup type

Present these four options and ask the user to choose:

> **Which type of mockup are you building?**
>
> **1. Multiple mockups for one client**
> Several related mockups under one overview page (like a prototype gallery). Each mockup lives in a subfolder (01/, 02/, ...). You provide a briefing and I build each one. Optionally based on Drupal admin HTML you share.
>
> **2. Single mockup for one client**
> One focused mockup on index.html. You provide a briefing and I build it. The resulting URL can be shared directly with the client.
>
> **3. AI search integration on a client site**
> I take the HTML of the client's existing website and add the Dropsolid RAG-powered AI search on top of it. You provide the client's search page URL and the Dropsolid backend URL.
>
> **4. AI inspiration pitch page**
> A slide-deck style pitch page (like trustedanswersenginepitchpage) that positions Dropsolid AI search as "Trusted Answers" for a specific prospect. You provide the prospect details and I adapt the page.

### Step 2: Ask for the local URL or port

Ask: "What port or URL is this project hosted on locally? (e.g. `8011` for http://localhost:8011/, or a full URL like a Dropsolid platform preview URL)"

Store this as the base URL for all Playwright testing in this session.

### Step 3: Ask the user to allow all fetches

Say exactly this:
> To avoid permission prompts during mockup building, please run:
> `/update-config allow all WebFetch and playwright browser calls`

Wait for confirmation before continuing.

### Step 4: Ask the user to allow all edits

Say exactly this:
> Also run this to allow file edits without prompting:
> `/update-config set defaultMode to acceptEdits`

Wait for confirmation before continuing.

### Step 5: Ask for the client website URL

Ask: "What is the client's current website URL? I will use it to extract their brand colors, favicon, and styling reference."

Fetch that URL with Playwright and extract:
- Primary and secondary brand colors (from CSS variables, backgrounds, buttons)
- Favicon URL (download it and embed as a base64 data URI in the HTML)
- Font stack or Google Fonts in use

---

## Global Rules (apply to ALL mockup types)

- **Framework:** Tailwind CSS via CDN (`<script src="https://cdn.tailwindcss.com"></script>`). No build step. No external CSS frameworks besides Tailwind.
- **Favicon:** Always fetch from the client website and embed as a base64 data URI so it works offline and on any host.
- **No em dashes** or any dash variant (U+2014, U+2013, U+2015, U+2E3A, U+2E3B, U+FE58, U+2012). Use commas, colons, or separate sentences instead.
- **No PHP / server-side code** unless the user explicitly says the environment supports it.
- **Mobile-first:** Design for mobile first. Use Tailwind responsive prefixes (sm:, md:, lg:) to enhance for larger screens. Mobile users are the largest share of web traffic.
- **Self-contained HTML:** All CSS inline or via Tailwind CDN. All JS inline. No external dependencies that could fail.
- **Before reporting any mockup done:**
  1. Use Playwright to navigate to the page at the local URL/port.
  2. Check the browser console for JS errors (`browser_console_messages`). Fix all errors before continuing.
  3. Take a screenshot and review it visually.
- **Large briefings:** When the user gives a complex or long description, ask clarifying questions one at a time until the requirements are fully clear before starting to build.

---

## Type 1: Multiple Mockups

### What to build
- `index.html` at the root: an overview page linking to all mockups
- `01/index.html`, `02/index.html`, ... : individual mockup pages

### Overview page style
Model the overview page on this reference: https://soudalaiinspiration.dev.sites.dropsolid-sites.com/

Style rules for the overview:
- White background, clean layout, minimal decoration
- Client logo top-left (fetch from their website or ask for a logo URL)
- Title: "[Client Name] AI Prototypes" or similar
- Numbered sections (large blue circle with number)
- Each section has a title, a short path/URL label, and cards
- Cards show: label (START, STEP 2, etc.), "Prototype" badge top-right, card title, short description, and a link path at the bottom
- The overview is low on text and styling: it is purely a navigation index

### Individual mockup pages
- Each lives in its own subfolder: `01/`, `02/`, etc.
- Full-page mockup with client branding applied
- Based on the briefing the user provides
- If the user shares Drupal admin HTML, use it as the structural starting point and apply client branding on top

### Workflow
1. Gather the full briefing from the user (ask questions if unclear)
2. Build the overview page first
3. Build each mockup in order, testing each one with Playwright before moving to the next
4. Update the overview page links as each mockup is completed

---

## Type 2: Single Mockup

### What to build
- Single `index.html` at the root (or the path the user specifies)

### Workflow
1. Gather the full briefing (ask questions if unclear)
2. Apply client branding (colors, font, favicon)
3. Build the mockup mobile-first
4. Test with Playwright: no console errors, screenshot review
5. The resulting URL (platform URL or localhost) can be shared directly with the client

---

## Type 3: AI Search Integration

### What to build
A standalone `index.html` that:
- Replicates the visual design of the client's existing search/website page
- Adds a working Dropsolid RAG-powered AI search experience on top

### Workflow

**Step A: Gather inputs**

Ask the user for:
1. The URL of the client's search page (or main page) to clone visually
2. The Dropsolid RAG backend URL (e.g. `https://liipaidemo.demo.sites.dropsolid-sites.com/`)

**Step B: Extract the RAG config**

Use Playwright to navigate to the backend URL and extract `window.drupalSettings.ai_search_block`:

```js
() => JSON.stringify(window.drupalSettings?.ai_search_block, null, 2)
```

Extract and record:
- `submit_url` (the query endpoint)
- `block_id`
- `stream` (boolean)

**Step C: Clone the client page visually**

Use Playwright to take a screenshot of the client's search page. Then build an HTML page that:
- Loads the client's existing CSS and JS from their domain (reference external URLs, do not copy)
- Keeps the client's header, navigation, and footer
- Replaces the body content with the AI search interface

**Step D: Build the AI search UI**

The AI search interface must:
- Have a prominent search input with placeholder text relevant to the client
- Have a search/submit button
- Show a loading state while the query is running
- Stream and display the AI answer incrementally as chunks arrive
- Show a "Copy" link below the answer

**API call pattern (streaming):**

```javascript
const response = await fetch(submitUrl, {
  method: 'POST',
  headers: { 'Content-Type': 'application/json', 'Accept': 'application/json' },
  body: JSON.stringify({ query, stream: 'true', block_id: blockId })
});

const reader = response.body.getReader();
const decoder = new TextDecoder();
let buffer = '';

while (true) {
  const { done, value } = await reader.read();
  if (done) break;
  buffer += decoder.decode(value, { stream: true });
  const chunks = buffer.split('|§|');
  buffer = chunks.pop();
  for (const chunk of chunks) {
    try {
      const data = JSON.parse(chunk);
      if (data.answer_piece) answerEl.textContent += data.answer_piece;
    } catch {}
  }
}
```

**Step E: Test**

1. Navigate to the page with Playwright
2. Type a test question in the search box
3. Verify the AI answer streams in without JS console errors
4. Take a screenshot

---

## Type 4: AI Inspiration Pitch Page

### What to build
A slide-deck style single-page HTML presentation that positions Dropsolid AI search as "Trusted Answers" for a specific prospect. Modeled on the trustedanswersenginepitchpage format.

### Structure
- Full-screen slides navigable with up/down arrow keys and on-screen arrows
- Slide counter (e.g. "03 / 12") top-right
- "TRUSTED ANSWERS" label on each slide
- Client-branded color scheme applied throughout
- Approximately 10-15 slides depending on the prospect

### Typical slide sequence
1. Title slide: "Trusted Answers" + strategic subtitle + "By Dropsolid AI for [Contact Names]"
2. The real question: positioning the core problem
3. Current mental model: how users currently experience the client's site/chatbot
4. Proposed mental model: what "Trusted Answers" looks like for this client
5. Comparison table: Chatbot vs Trusted Answers (with client-specific rows)
6. Why this client specifically: their audience segments and use cases
7. Commercial flywheel: how helping leads to sales for this client
8. Intent becomes visible: example questions mapped to commercial signals
9. Context makes it relevant: how the same question gets better answers in different contexts
10. Technical overview: Drupal + RAG architecture (keep it simple)
11. Next steps / call to action

### Inputs to gather from the user
Ask these questions before building (one at a time if the user needs prompting):

1. **Prospect name and main contact names** (for the title slide dedication)
2. **Language:** Dutch or English (or both)?
3. **Audience segments:** Who are the prospect's main user types? (e.g. investors, renters, students, B2B partners)
4. **Current search/chat situation:** What does the prospect currently use? (chatbot name, current behavior)
5. **Key use cases:** What are 3-4 example questions a visitor might ask this client's site?
6. **Screenshots:** Do you want me to take screenshots of the prospect's current site automatically (provide the URL), or will you provide them manually?

### Screenshots
- If the user provides a URL: use Playwright to take screenshots of the current site's search/chat UI, and a screenshot showing how "Trusted Answers" would overlay it (mock this visually in HTML/CSS)
- If the user provides screenshots manually: embed them as base64 data URIs

### Slide navigation
Implement with vanilla JS:
- Arrow keys (up/down) navigate slides
- On-screen chevron buttons for mobile
- Smooth CSS transition between slides
- Current slide index shown as "XX / YY"

---

## Completing a Session

When the mockup is ready:
1. Confirm zero JS console errors via Playwright
2. Take a final screenshot at both mobile (375px) and desktop (1280px) viewport widths
3. Report the local URL and remind the user they can share the platform URL directly with the client

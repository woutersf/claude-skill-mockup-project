# mockup - fast-track client mockup generator

Generates client-ready HTML mockups from a briefing. Handles 4 types: multi-mockup overview pages, single-page mockups, Dropsolid AI search integrations, and AI inspiration pitch pages.

## Install

### Install from woutersf-marketplace

```shell
/plugin marketplace add woutersf/woutersf-marketplace
```

```shell
/plugin install mockup@woutersf-marketplace
```

## How it works

Invoke `/mockup` in any Claude Code session inside a client project repo. Claude will:

1. Ask which of the 4 mockup types you need
2. Ask for your local port or URL for browser testing
3. Guide you to allow fetches and edits without permission prompts
4. Fetch the client's website for brand colors and favicon
5. Build the mockup(s) with Tailwind CSS, mobile-first
6. Test with Playwright: zero JS console errors required before finishing

## Mockup types

**1. Multiple mockups** - Overview index page with numbered sections linking to subfolders (01/, 02/, ...). Each subfolder contains a standalone mockup. Based on a briefing you provide.

**2. Single mockup** - One focused index.html. The resulting URL can be shared directly with the client via the Dropsolid platform.

**3. AI search integration** - Clones the client's existing website visually and adds a working Dropsolid RAG-powered AI search overlay. Automatically detects the query endpoint and block ID from `drupalSettings.ai_search_block`.

**4. AI inspiration pitch page** - A slide-deck style pitch page (like trustedanswersenginepitchpage) that positions Dropsolid AI search as "Trusted Answers" for a specific prospect. Customized per client: language, audience segments, example questions, and branding.

## Requirements

- Claude Code CLI
- Playwright MCP plugin installed
- A Dropsolid project repo with a served docroot (local port or platform URL)

## More skills

This plugin is part of the [woutersf-marketplace](https://github.com/woutersf/woutersf-marketplace). Browse it for more Claude Code skills and plugins, or add the whole marketplace at once:

```shell
/plugin marketplace add woutersf/woutersf-marketplace
```

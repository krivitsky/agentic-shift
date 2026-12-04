<p align="center">
  <img src="public/images/agentic-shift-banner.png" alt="Agentic Shift — org design, then AI" width="900">
</p>

# Agentic Shift

<!-- MANIFESTO:START -->

> _Generated from the live homepage source [`public/v4/index.html`](public/v4/index.html) by `node manifesto/build.js`. Do not edit this section by hand._

_The technology has arrived. But are our organizations shaped to benefit from it?_

## Why shift?

We use AI tools every day, and we enjoy them. But AI is a democratized technology: everyone has it, so on its own it gives no one an edge. It amplifies whatever an organization already is.

That puts the real work on leaders. Each organization has to decide what the shift means for it: which advantage it wants to amplify, and how its structures, roles and rules need to change to get there. Sprinkling AI over old structures because vendors spread FOMO is not that work.

And the redesign covers people, not only agents. Building harnesses for AI is half the job. The other half is amplifying human intelligence: how people learn, judge and decide when agents do more of the work.

Below are the shifts we see in organizations that get real benefit from AI. Each one is a direction, not a destination: how far to take it is your call.

## Own your shift

- **narrow specialists → complete craftspeople** — We grow from narrow, assembly-line specialists into end-to-end craftspeople, with AI filling the specialist gaps and helping us enter new domains.
- **counting output → owning outcomes** — We stop counting output and own the complete value loop: we ensure real customer impact, experiment, and change course as the evidence comes in.
- **coding features → designing agentic systems** — We stop coding features one by one and design the agentic systems that build them: the specs, context, skills and workflows that let agents turn intent into working software, and that improve with every iteration.
- **approval gates → built-in guardrails** — We replace quality checks by gatekeepers (QA stages, review queues, change boards) with guardrails built into our agentic systems: tests, specs and automated checks that every change must pass, owned by us, the people who build the product.
- **owning components → cocreating the whole** — When each team owns a component, work breaks into dependencies, handoffs and integration meetings. Instead, we cocreate across the whole product with our agents and with each other, and move to where the most valuable work is as priorities change.
- **the telephone game → zero distance to users** — We end the telephone game through manager-proxies and the era of “IT sitting in the basement”. We work at zero distance with customers and users, to empathize, analyze, and synthesize firsthand.

## How far to shift?

These shifts are not a checklist. Not every organization needs all six, and not all to the same depth. Which ones matter, and how far and how fast you take each, depends on how boldly your organization wants to amplify its competitive advantage.

Revisit your choices as you learn. That is how you lead the agentic shift and make it happen on your terms, for the benefit of your business.

<!-- MANIFESTO:END -->

Live at **[agenticshift.org](https://agenticshift.org)**.

---

## Tech Details

The website for agenticshift.org — the manifesto above, and the Agentic Shift Munich meetups.

### Pages
- **`/`** — the manifesto (English). Also in
  [German](https://agenticshift.org/de/), [Dutch](https://agenticshift.org/nl/),
  [French](https://agenticshift.org/fr/), [Italian](https://agenticshift.org/it/),
  [Spanish](https://agenticshift.org/es/), [Portuguese](https://agenticshift.org/pt/),
  [Czech](https://agenticshift.org/cz/), [Ukrainian](https://agenticshift.org/uk/),
  [Russian](https://agenticshift.org/ru/), [Chinese](https://agenticshift.org/zh/), and
  [Japanese](https://agenticshift.org/ja/) — one directory each under `public/`.
- **`/munich`** — the Munich meetups: next event, Luma calendar, organizers, community, past
  events (`public/munich/index.html`).

### Stack
- Plain static site — HTML + CSS in `public/`, **no dependencies, no deploy-time build**.
- Production serves `public/` statically via Vercel (`vercel.json`), which resolves clean URLs
  like `/munich` on its own.
- The manifesto pages (`public/index.html` + `public/<lang>/index.html`) are **generated** — see
  [Editing the manifesto](#editing-the-manifesto). The generated HTML is committed, so the deploy
  itself still runs no build.

### Run locally

```bash
npx serve public      # → http://localhost:3000
```

### Deploy
Auto-deploys to [Vercel](https://vercel.com) on push to `main`.

### Design system
All manifesto pages share `public/css/shift.css` — ink `#05090d`, teal `#3ddc9a`, amber `#e8a33d`,
Poppins headings + JetBrains Mono labels. `/munich` layers on `public/css/meetups.css`.

### Editing the manifesto
The manifesto text is **not** edited in the HTML — the pages are generated from content files:

- Copy per language: [`manifesto/content/en.json`](manifesto/content/en.json) (canonical),
  [`de`](manifesto/content/de.json), [`nl`](manifesto/content/nl.json),
  [`fr`](manifesto/content/fr.json), [`it`](manifesto/content/it.json),
  [`es`](manifesto/content/es.json), [`pt`](manifesto/content/pt.json),
  [`cs`](manifesto/content/cs.json), [`uk`](manifesto/content/uk.json),
  [`ru`](manifesto/content/ru.json), [`zh`](manifesto/content/zh.json),
  [`ja`](manifesto/content/ja.json).
- Markup, once: [`manifesto/template.html`](manifesto/template.html).
- Generator (zero-dep, plain Node): [`manifesto/build.js`](manifesto/build.js).

To change wording or fix a translation, edit the relevant `content/*.json`, then regenerate:

```bash
node manifesto/build.js
```

The build regenerates every translated page plus `public/sitemap.xml`, and the manifesto sections of
this README and `public/llms.txt` (all between `MANIFESTO` markers). The English homepage is one of
the hidden version pages (`public/vN/index.html`), named in `manifesto/live.json`: the build copies
it to `public/index.html` with the homepage head.

**Adding a language:** drop a new `content/<lang>.json` (copy `en.json`, translate the values),
add the locale to `ALL_LANGS` / `OG_LOCALE` / `LANGBAR_LABEL` in `build.js`, and run it — the switcher,
`hreflang`, and sitemap update automatically. The English `from → to` term pairs render beneath each
translated pair — don't restate them. Never hand-edit generated files (they carry a `GENERATED`
banner or `MANIFESTO` markers).

### Contributing
Open an issue or a pull request. Translations especially welcome — edit the content files above, not
the HTML. This site is meant to spread: **share it, propose improvements, and put the ideas to work
in your own organization.**

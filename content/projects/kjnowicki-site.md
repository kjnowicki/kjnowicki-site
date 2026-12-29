## From Zero-Library Vanilla JS (`old.kjnowicki.pl`) to Flutter Web

My personal site has evolved across distinct engineering experiments:

- **Phase 1 — `old.kjnowicki.pl` ([kjnowicki-old](https://github.com/kjnowicki/kjnowicki-old))**: Built as a web fundamentals exploration first and portfolio second. Using **pure HTML, CSS, JavaScript, and PHP with zero libraries**, I wrote my own `CustomElement`, `router.js`, and variable-backed content injection system specifically to understand what frameworks like Angular and React abstract away under the hood.
- **Phase 2 — `kjnowicki-site` (this Flutter Web app)**: Built around a single Git-tracked `content/` directory shared between the web UI and `content/knowledge_base.json`.
  - **Zero-drift updates**: Updating JSON or Markdown under `content/` updates the site and compiles a fresh schema v2.0 knowledge base snapshot.
  - **Validation first**: `tool/validate_content.dart` enforces schemas, slugs, links, and zero-mock guards before any build or sync.
  - **Incremental chat legitimacy**: Starts with real, strictly grounded client-side KB search and upgrades cleanly to a scoped, rate-limited external KB API once benchmarked.

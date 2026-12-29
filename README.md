# kjnowicki-site

Personal Flutter Web site for **Krzysztof Nowicki** — QA Tech Lead & problem solver.

## Single Source of Truth (`content/`)

All website copy, links, career entries, projects, articles, history updates, and chat suggestions live in `content/`:

- `content/profile.json` — owner name, tagline, About intro, highlights, and skill groups
- `content/links.json` — verified external profile & contact links
- `content/career.json` — career metrics and role timeline
- `content/projects.json` + `content/projects/<slug>.md` — real project entries and Markdown write-ups
- `content/articles.json` + `content/articles/<slug>.md` — published articles in Markdown
- `content/history.json` — chronological site & personal milestones
- `content/suggestions.json` — curated Home chat suggestions (auto-filtered when a section is empty)
- `content/knowledge_base.json` — generated schema v2.0 snapshot bundled for local KB search and synced to the external Knowledge Base API

## Local Workflow

```powershell
# 1. Validate schemas, links, slugs, and zero-mock guards
dart run tool/validate_content.dart

# 2. Compile content/knowledge_base.json from all content/ files
dart run tool/sync_knowledge_base.dart --dry-run

# 3. Analyze & run tests
flutter analyze
flutter test

# 4. Run locally
flutter run -d chrome
```

## Connecting the External Chat API (No Client-Side Secrets)

The browser client never embeds an API key. Point `CHAT_API_URL` to a scoped, CORS-restricted, rate-limited public endpoint (e.g., Caddy + `AIToolRouter` pinned server-side to `kb_reference = "kjnowicki-site"`):

```powershell
flutter run -d chrome --dart-define=CHAT_API_URL=https://api.example.com/public/kjnowicki-chat
```

When `CHAT_API_URL` is omitted (or if the external endpoint is temporarily unreachable/busy), chat automatically answers using real client-side search over the bundled `content/knowledge_base.json`.

## Shared Hosting Release Build

Run the release script and upload the generated `build/web/` contents (including `.htaccess`) to your web host via SFTP/cPanel:

```powershell
.\tool\build_web_release.ps1
# Or with live external Chat API:
.\tool\build_web_release.ps1 -ChatApiUrl "https://api.example.com/public/kjnowicki-chat"
```

## Knowledge Base Sync Workflow

`.github/workflows/update-knowledge-base.yml` validates all `content/` files, compiles `content/knowledge_base.json`, and pushes the snapshot on `main` when these GitHub repository secrets are configured:

- `KB_API_URL`: External endpoint accepting the compiled JSON payload via HTTP `POST`
- `KB_API_KEY` *(optional)*: Bearer token sent in the `Authorization` header (kept strictly server-side in GitHub Actions)

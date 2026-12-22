# kjnowicki-site

Personal Flutter Web site for **Krzysztof Nowicki** — QA Tech Lead & problem solver.

## Features

- **Home & Query-Assisted Chat**:
  - Predefined query suggestions filtered dynamically as the user types (no AI required for suggestions).
  - Submitting a query smoothly expands the chat upward (while keeping the bottom navigation hub visible) with a **Collapse** button.
  - Connects to an external Chat API via `--dart-define=CHAT_API_URL=...` (and falls back cleanly to rich mocked responses locally).
  - Clickable subpage links inside responses (`projects/{slug}`, `articles/{slug}`, etc.) open an interactive preview tooltip with the page description and an **Open in new page** button.
- **Links Modal & History Page**:
  - `LINKS` opens a modal with 3rd-party profiles and contact links.
  - `HISTORY` (`/history`, also aliased from `/blog`) displays recent updates about the website and Krzysztof.
- **Persistent Expandable Bottom Navigation Hub**:
  - Stays pinned at bottom-center across all routes.
  - Expands on **hover** (desktop) or **tap** (mobile) into the 4 dark-colored section tiles: **About me** (dark blue), **Career** (dark brown), **Projects** (dark red), **Articles** (dark green), styled with white text + 2px black stroke.
- **Dynamic Ambient Lighting & Home Button**:
  - Home uses a dark-grey-closer-to-black canvas; subpages softly transition a circular radial light gradient matching the section color.
  - A **Home** button appears in the bottom-right corner whenever navigating away from `/`.
- **Subpages**:
  - `/projects/{slug}` and `/articles/{slug}` detail subpages.
  - `/about` and `/career` single-level pages.

## Running Locally

```bash
flutter pub get
flutter run -d chrome
```

To connect a live external Chat API endpoint:

```bash
flutter run -d chrome --dart-define=CHAT_API_URL=https://your-api.example.com/chat --dart-define=CHAT_API_KEY=your_token
```

## Knowledge Base Sync Workflow

`.github/workflows/update-knowledge-base.yml` compiles `content/history.json`, site route metadata, and recent git commits into `content/knowledge_base.json` using `tool/sync_knowledge_base.dart`.

Configure these repository secrets in GitHub to enable automatic pushes on `main`:
- `KB_API_URL`: External endpoint accepting the compiled JSON payload via HTTP `POST`
- `KB_API_KEY` *(optional)*: Bearer token sent in the `Authorization` header

Run locally to preview the generated snapshot:

```bash
dart run tool/sync_knowledge_base.dart --dry-run
```

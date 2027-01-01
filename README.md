# 4d-demo-grantpath-ai
# GrantPath

GrantPath is a native 4D grant-administration application for the fictional Civic Futures Foundation. It turns accountability requirements into executable controls across eligibility, assessment, panel decisions, agreements, milestones, variations, payments, and audit.

![GrantPath accountability cockpit](docs/screenshots/grantpath-dashboard.png)

## What is included

- **Native 4D product:** a single-window accountability cockpit, focused operational dialogs, preferences, themes, English/Japanese localization, guided walkthrough, and printable forms.
- **Governed domain:** 22 related tables with transactional ORDA services, immutable agreement versions, conflict-safe scoring, budget controls, approval segregation, payment gates, and reason-bearing audit events.
- **Deterministic demonstration:** eight applications spanning eligible, ineligible, reserve, assessment, and awarded outcomes.
- **Public integrations:** Nager.Date and Nominatim adapters with persisted provenance, cache expiry, and stale-cache fallback.
- **Operational documents:** verified panel decision, grant agreement, and payment advice PDFs plus an audit CSV.
- **Showcase:** a polished Astro site built around the genuine 4D runtime screenshot and an original two-page product brochure.

## Verified result

The final validation used **4D 21.3 LTS build 100719**:

- compilation returned `{"success":true,"errors":[]}`;
- all **9/9** fresh-data acceptance scenarios passed;
- a second 4D process reopened the data and verified 7 users, 8 organisations, 8 applications, agreement version 2, a blocked payment, and 5 audit events;
- English and Japanese native windows were captured from the running application;
- all three operational PDFs and the audit CSV were generated from persisted records;
- `astro check` and `astro build` completed with zero diagnostics.

The complete evidence is in [`evidence/`](evidence/) and [`docs/VALIDATION.md`](docs/VALIDATION.md).

## Run the native application

Open [`Project/GrantPath.4DProject`](Project/GrantPath.4DProject) with 4D 21.3 LTS or later. `On Startup` seeds the deterministic demonstration data idempotently and opens the accountability cockpit.

For command-line validation with the installed 4D tools:

```sh
tool4d --project Project/GrantPath.4DProject \
  --startup-method=TEST_Run \
  --data /tmp/GrantPath.4DD \
  --create-data \
  --skip-onstartup
```

The compile, persistence, document, and screenshot entry methods are documented in [`docs/VALIDATION.md`](docs/VALIDATION.md).

## Run the showcase

[View the published GrantPath showcase](https://miyako.github.io/4d-demo-grantpath-ai/).

```sh
cd site
npm ci
npm run build
npm run dev
```

GitHub Pages deployment is defined in [`.github/workflows/deploy-pages.yml`](.github/workflows/deploy-pages.yml). Astro remains a showcase only; the native 4D application is the product.

## Documentation

- [Architecture and domain model](docs/ARCHITECTURE.md)
- [User guide and walkthrough](docs/USER-GUIDE.md)
- [Validation and evidence](docs/VALIDATION.md)
- [Public API integration](docs/API-INTEGRATION.md)
- [Product brochure](docs/documents/GrantPath-Product-Brochure.pdf)

## AI position

GrantPath deliberately does not place AI-generated recommendations inside award or payment decisions. Defensible public-interest decisions must remain attributable to explicit criteria, disclosed conflicts, recorded human reasons, and inspectable calculations. AIKit can be added later for assistive, non-decisional tasks only after model configuration, privacy, provenance, review, and failure behavior are specified.

## Build measurement

The build began at **2027-01-01 14:34:58 JST**. Final duration and measured token totals are recorded at the delivery checkpoint below; these values come from the Copilot session store and are not estimates.

- **Elapsed wall-clock time to documentation checkpoint:** 23 minutes 16 seconds (14:34:58–14:58:14 JST).
- **Model calls recorded:** 140.
- **Input tokens:** 18,821,908.
- **Output tokens:** 99,674.
- **Input + output tokens:** 18,921,582.
- **Additional runtime counters:** 18,343,439 cache-read tokens, 475,756 cache-write tokens, and 13,196 reasoning tokens.

The token categories are reported exactly as exposed by the local Copilot session database at the checkpoint. They are shown separately because cache and reasoning counters can overlap billing or context accounting semantics; no dollar cost or reconstructed total is asserted.

## Scope limits

This demonstration does not include a production identity provider, bank-account verification, recipient self-service portal, or live grant-provider credentials. Public API access degrades to persisted cache data. Runtime data files are intentionally not committed.
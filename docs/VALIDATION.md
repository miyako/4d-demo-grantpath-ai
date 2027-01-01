# Validation record

## Environment

- 4D 21.3 LTS build 100719
- macOS
- `tool4d` for compilation, fresh-data acceptance, persistence, and document generation
- full 4D GUI for real runtime screenshots
- Node.js and Astro 5 for the showcase
- headless Google Chrome for the showcase capture and brochure PDF

## Native compile

`COMPILE_Check` executed 4D's `Compile project` command and returned:

```json
{"success":true,"errors":[]}
```

Raw output: [`evidence/compile.txt`](../evidence/compile.txt)

## Acceptance scenarios

`TEST_Run` created a fresh `.4DD`, seeded it twice, and passed 9/9 cases:

1. complete in-range application is eligible;
2. conflicted assessor cannot submit scores;
3. conflict-free weighted scoring produces ranking;
4. award commitments cannot exceed round budget;
5. incomplete agreement documents block payment release;
6. programme and finance approvers are distinct;
7. variation creates an immutable agreement version;
8. every audit event carries a reason;
9. a second seed run creates no duplicates.

Machine-readable result: [`evidence/acceptance.json`](../evidence/acceptance.json)

## Restart persistence

A second `tool4d` process reopened the same data file and verified:

| Record | Persisted result |
| --- | ---: |
| Users | 7 |
| Organisations | 8 |
| Applications | 8 |
| Agreements | 1 |
| Current agreement version | 2 |
| Payment status | `blocked` |
| Audit events | 5 |

Machine-readable result: [`evidence/persistence.json`](../evidence/persistence.json)

## Native UI capture

The full 4D application opened the `GrantPath` form with real seeded data. A runtime form screenshot was captured only after correcting a GUI-only search expression discovered by the first live launch.

- [English cockpit](screenshots/grantpath-dashboard.png)
- [Japanese localization capture](screenshots/grantpath-dashboard-ja.png)

## Generated documents

Three independent 4D processes generated nonblank native print-form PDFs because multiple print destinations in one headless process proved unreliable:

| Document | Verified size |
| --- | ---: |
| Panel decision | approximately 25 KB |
| Grant agreement | approximately 20 KB |
| Payment advice | approximately 13 KB |

The application also generated an 848-byte audit CSV. The showcase brochure is a two-page, text-bearing PDF generated from the built Astro brochure route.

## Showcase

`npm run build` runs `astro check` before the static build. The final run reported zero errors, warnings, or hints and generated the home and brochure routes.

The built page was loaded in a browser canvas and independently captured with headless Chrome:

- [Showcase screenshot](screenshots/grantpath-showcase.png)
- [Product brochure](documents/GrantPath-Product-Brochure.pdf)

## Reproducibility notes

- Runtime `.4DD`, index, and journal files are deliberately excluded from source control.
- The deterministic seed makes the functional scenario reproducible.
- Public integrations can vary with network availability; cache provenance and stale fallback keep the behavior explicit.
- PDF byte sizes may vary by operating system fonts and 4D build.

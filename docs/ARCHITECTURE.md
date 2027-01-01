# GrantPath architecture

## Product shape

GrantPath is a native 4D desktop application. The main `GrantPath` project form is an accountability cockpit: round exposure, applications, exceptions, activity, and an inspector remain visible while focused methods and forms execute controlled operations.

The system is layered as follows:

1. **Project forms and form classes** present native UI and bind collections, selections, metrics, filters, themes, and actions.
2. **Domain services** own business rules and transactions. UI methods call services rather than writing protected records directly.
3. **ORDA entities and relations** provide typed traversal across the grant lifecycle.
4. **Audit service** records actor, action, entity, reason, and occurrence for material changes in the same transaction.
5. **Document service** renders operational PDFs and audit exports from persisted records.
6. **Integration service** accesses public APIs through a provenance-bearing cache.

## Domain model

The catalog contains 22 tables:

| Area | Tables |
| --- | --- |
| Identity and parties | `Users`, `Organisations`, `Contacts` |
| Programme setup | `FundingRounds`, `Criteria` |
| Intake and eligibility | `Applications`, `ApplicationDocuments`, `EligibilityChecks` |
| Assessment | `AssessorAssignments`, `ConflictDeclarations`, `Scores` |
| Decisions | `PanelDecisions` |
| Contracting | `GrantAgreements`, `AgreementVersions`, `Variations` |
| Delivery and finance | `Milestones`, `MilestoneEvidence`, `Payments`, `BudgetLines` |
| Governance and platform | `AuditEvents`, `AppPreferences`, `ApiCache` |

Relations make the lifecycle directly traversable: round to applications, application to assessment and decision, decision to agreement, agreement to immutable versions and milestones, and milestone to evidence and payments.

## Transaction boundaries

- Eligibility evaluation saves the result and its audit event together.
- Conflict declarations and score submission enforce assignment and conflict rules before persistence.
- Panel awards verify eligibility and the remaining round budget.
- Agreement variations create a new immutable snapshot and update the current version atomically.
- Payment release requires agreement documents, milestone evidence, programme approval, finance approval, and distinct approvers.

Errors are raised explicitly with domain messages; no failed operation is returned in a success-shaped object.

## Search, preferences, and localization

The cockpit searches application references, titles, and organisations, then applies status filters. Preferences persist language, appearance, and startup behavior per user. Shared CSS implements the visual system, while platform-specific adjustments preserve native macOS and Windows behavior.

English and Japanese XLIFF resources use explicit ID-based strings in database-level `Resources/<lang>.lproj` folders.

## Demonstration data

`SeedService` creates a fixed, idempotent scenario with:

- 7 users across programme, assessment, panel, finance, audit, and administration roles;
- 8 applicant organisations and applications;
- a failed eligibility case;
- conflict-free and conflicted assessor assignments;
- weighted scores and panel decisions;
- one versioned grant agreement and milestone;
- one payment blocked by incomplete agreement documents;
- reason-bearing audit events.

This dataset is designed for repeatable walkthroughs and executable acceptance tests, not production use.

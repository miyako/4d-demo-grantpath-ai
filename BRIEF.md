## 9. GrantPath --- grant programme and milestone accountability

**Business:** Civic Futures Foundation distributes grants to community
organisations. It needs to manage applications, assessment panels,
conflicts of interest, award conditions, staged payments, milestone
evidence, budget changes, and final acquittals.

**Product objective:** Build a grant administration desktop application
that provides a defensible audit trail from application intake to final
close-out.

**Core users:** Programme officer, assessor, panel chair, finance
officer, grant recipient liaison, auditor.

**Principal workflows:** 1. Configure funding rounds, eligibility rules,
deadlines, scoring criteria, available budgets, and required
attachments. 2. Register applicants and organisations with contacts,
legal status, bank/payment verification status, and related-party
declarations. 3. Receive applications and validate mandatory fields and
eligibility. 4. Assign independent assessors, record
conflict-of-interest declarations, and prevent conflicted assessors from
scoring. 5. Score applications against weighted criteria and record
comments and evidence references. 6. Prepare a panel decision record
with ranking, approved amount, conditions, and reasons for departures
from ranking. 7. Create grant agreements with milestones, payment
schedules, reporting requirements, and permitted budget categories. 8.
Review milestone submissions and evidence; approve, query, reject, or
waive with a reason. 9. Release payments only when agreement conditions
and finance controls are satisfied. 10. Close grants after final report,
financial acquittal, and any outstanding recovery or variation is
resolved.

**Rules the application must enforce:** - Applications are immutable
after the deadline except through a controlled clarification or
authorised reopening. - An assessor with a declared conflict cannot
score or vote on that application. - Award commitments cannot exceed the
funding round budget. - Payment release requires the configured
milestone and finance approvals. - Agreement variations are versioned
and do not rewrite previously issued agreements or payment decisions. -
Every decision, override, waiver, and status transition records actor,
timestamp, and reason.

**Key screens and outputs:** Funding round dashboard; application
register; eligibility checker; assessor workspace; conflict register;
panel decision sheet; agreement register; milestone tracker; payment
authorisation; acquittal checklist; audit export.

**Demonstration scenario:** A panel ranks three applications. One
assessor declares a conflict on the highest-ranked application and is
excluded from its scoring. The panel records a justified award decision,
then the first instalment remains blocked until required agreement
documents are complete.

**Acceptance evidence:** Eligibility boundary tests; conflict exclusion;
weighted scoring; budget ceiling; approval segregation; milestone
payment gates; agreement versioning; audit completeness; restart
persistence.

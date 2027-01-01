# Public API integration

GrantPath includes two optional public-data adapters:

| Provider | Purpose | Endpoint style |
| --- | --- | --- |
| Nager.Date | Public-holiday context for milestone and payment scheduling | country/year holiday list |
| Nominatim | Organisation and project-location geocoding | structured search |

Responses are persisted in `ApiCache` with provider, request identity, fetched time, expiry, payload, and provenance. The integration service uses fresh cached data first, refreshes when permitted, and can return explicitly stale cached data when the network is unavailable.

No public response determines eligibility, award, or payment approval by itself. External data is contextual and reviewable; authoritative decisions remain inside the transactional GrantPath domain.

Production deployment should add:

- an identifying Nominatim user agent and usage-policy review;
- request throttling and operational monitoring;
- configurable retention and redaction;
- service-specific timeout and retry policy;
- privacy review before sending recipient addresses.

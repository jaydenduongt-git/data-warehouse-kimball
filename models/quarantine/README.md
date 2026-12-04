# Quarantine Layer (`quarantine`)

Holds structurally invalid or malformed source records (e.g., missing primary keys, unparseable timestamps, negative/corrupt quantities where invalid by contract) separately from `analytics` facts.

Valid business exclusions (e.g., internal/test projects) remain in `analytics` facts tagged via `reportingStatus = 'excluded'` or `'review'`, never in `quarantine`.

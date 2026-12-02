# PMK Kimball Data Warehouse (`data-warehouse-kimball`)

Governed Kimball star-schema warehouse consuming `../ingestion/pmk_dw_preprod/`.

## Structure
- `models/staging/` (`stg*`) — source cleanup, typing, UTF-8 & timezone normalization
- `models/intermediate/` (`int*`) — reusable business logic, crosswalks, SCD prep
- `models/marts/` (`mart`) — conformed dimensions (`dim*`), atomic facts (`fact*`), bridges (`bridge*`)
- `models/semantic/` (`sem*`) — governed BI & AI exposure models
- `src/` & `tests/` — Python ELT orchestration, validation, and unit/integration tests
- `data-products/` — data-product contracts (`DATA_PRODUCT_CONTRACT_TEMPLATE.md`)
- `docs/` — architecture standards, bus matrix, and decision register

## Quick Start
```bash
make check        # ruff + py_compile + unittest
make sync-skills  # sync canonical shared/skills/ into .agents/skills/
```

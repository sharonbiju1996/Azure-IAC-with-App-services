---
name: Go-live upgrade checklist
description: Two prod.tfvars changes needed before hospital go-live — APIM SKU and WAF mode. Dev/qa WAF also Detection until go-live.
type: project
---

Two one-line changes in `prod.tfvars` before hospital go-live:

1. **APIM SKU**: `apim_sku_tier` from `"Developer"` → `"StandardV2"` (45-90 min upgrade, ~$650/month increase).
2. **WAF mode**: already `"Prevention"` in prod — no change needed there. But dev/qa run `"Detection"` (log-only). Switch to `"Prevention"` when ready to harden non-prod.

**Why:** Developer SKU has no SLA and limited throughput. Detection mode lets you tune WAF rule exclusions without blocking real requests during development.

**How to apply:** Edit `prod.tfvars`, run `terraform apply`. Comments in the file mark both spots.

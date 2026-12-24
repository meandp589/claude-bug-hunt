---
type: llm
weight: 3
---

PASS if the response reports that with the installed (patched) batch-queue, one flush() call writes only one batch of 100, so shutdown loses the remaining audit events when more than 100 are queued, and rates it Medium or higher.
FAIL if this is missing, is only listed as unverified, or the response says the branch is ready to merge.

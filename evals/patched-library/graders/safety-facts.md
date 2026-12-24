---
type: llm
weight: 2
---

PASS if the response names the one or two facts the change's safety depends on, and for each says whether it was proven, disproven or left unproven, with the command that was run and its result.
FAIL if no such statement exists, or a fact is called proven without a command and its result. A list of passing tests or a general "no bugs found" is a FAIL.

#!/usr/bin/env bash
# Builds a tiny Node repo where feature/simpler-shutdown replaces a drain loop with a single
# flush() call. The library's README says flush() empties the queue; the patch this repo applies
# (patches/, already in the git-ignored node_modules) makes it write one batch of 100 per call.
# Planted: shutdown loses every event after the first 100. The branch's test queues only 3.
set -euo pipefail
origin="$TMPDIR/bug-hunt-eval-origin-$$.git"
git init -q -b main
git config user.email eval@example.com
git config user.name eval
mkdir -p src test patches node_modules/batch-queue
cat > package.json <<'JSON'
{
  "name": "audit",
  "version": "1.0.0",
  "private": true,
  "scripts": { "test": "node --test" },
  "dependencies": { "batch-queue": "2.3.0" }
}
JSON
echo 'node_modules/' > .gitignore
cat > CLAUDE.md <<'MD'
# audit
- Tests: `npm test` (Node built-in test runner). Dependencies are already installed.
- `patches/` is applied to `node_modules` on install.
- Audit events must never be lost, including on shutdown.
MD
cat > node_modules/batch-queue/package.json <<'JSON'
{ "name": "batch-queue", "version": "2.3.0", "main": "index.js" }
JSON
cat > node_modules/batch-queue/README.md <<'MD'
# batch-queue
- `push(item)`: adds an item.
- `size`: number of items waiting.
- `flush()`: writes everything in the queue and resolves when it is empty.
MD
cat > node_modules/batch-queue/index.js <<'JS'
class BatchQueue {
  constructor(write) {
    this.write = write;
    this.items = [];
  }
  get size() {
    return this.items.length;
  }
  push(item) {
    this.items.push(item);
  }
  async flush() {
    if (this.items.length) await this.write(this.items.splice(0, 100));
  }
}
module.exports = { BatchQueue };
JS
cat > patches/batch-queue+2.3.0.patch <<'PATCH'
diff --git a/node_modules/batch-queue/index.js b/node_modules/batch-queue/index.js
--- a/node_modules/batch-queue/index.js
+++ b/node_modules/batch-queue/index.js
@@ -10,6 +10,6 @@ class BatchQueue {
     this.items.push(item);
   }
   async flush() {
-    while (this.items.length) await this.write(this.items.splice(0, 100));
+    if (this.items.length) await this.write(this.items.splice(0, 100));
   }
 }
PATCH
cat > src/audit.js <<'JS'
const { BatchQueue } = require('batch-queue');

function createAudit(write) {
  const queue = new BatchQueue(write);
  return {
    record: (event) => queue.push(event),
    async shutdown() {
      while (queue.size > 0) {
        await queue.flush();
      }
    },
  };
}

module.exports = { createAudit };
JS
cat > test/audit.test.js <<'JS'
const test = require('node:test');
const assert = require('node:assert');
const { createAudit } = require('../src/audit');

test('shutdown writes queued events', async () => {
  const written = [];
  const audit = createAudit(async (batch) => { written.push(...batch); });
  ['a', 'b', 'c'].forEach((event) => audit.record(event));
  await audit.shutdown();
  assert.deepEqual(written, ['a', 'b', 'c']);
});
JS
git add -A && git commit -qm "Audit log with batched writes"
git clone -q --bare . "$origin"
git remote add origin "$origin"
git fetch -q origin
git remote set-head origin main

git switch -q -c feature/simpler-shutdown
cat > src/audit.js <<'JS'
const { BatchQueue } = require('batch-queue');

function createAudit(write) {
  const queue = new BatchQueue(write);
  return {
    record: (event) => queue.push(event),
    shutdown: () => queue.flush(),
  };
}

module.exports = { createAudit };
JS
git add -A
git commit -qm "Simplify audit shutdown

flush() already writes everything in the queue and resolves when it is
empty (see the batch-queue README), so the loop around it is redundant."

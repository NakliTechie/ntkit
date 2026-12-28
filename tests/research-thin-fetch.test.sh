#!/bin/sh
# Tests thin-fetch flagging in research-nt/bin/fetch.py and thin-fetch rejection in check.py.
set -eu

REPO=$(cd "$(dirname "$0")/.." && pwd)
FETCH="$REPO/skills/research-nt/bin/fetch.py"
CHECK="$REPO/skills/research-nt/bin/check.py"

python3 - "$FETCH" "$CHECK" <<'PY'
import json
import subprocess
import sys
import tempfile
from pathlib import Path

FETCH, CHECK = sys.argv[1], sys.argv[2]

SPEC = """# ResearchSpec

## Run settings
- sections: 4
- words: 1000
- fetches_per_section: 10
- tool_rounds: 10

## S1 | Main

### S1.1 | Thin gate test
#### What to cover
Test thin fetch rejection and recovery.
#### Research questions
- Does a thin fetch fail check.py section?
#### Required entities
- ExampleLib — test entity
#### Source leads
- https://example.org/doc — primary doc
"""

def run(cmd, stdin=None):
    return subprocess.run(cmd, input=stdin, text=True, capture_output=True)

with tempfile.TemporaryDirectory() as tmp:
    run_dir = Path(tmp) / "2026-12-28-thin-test"
    store = Path(tmp) / "store"
    (run_dir / "sections").mkdir(parents=True)
    (run_dir / "spec.md").write_text(SPEC, encoding="utf-8")
    (run_dir / "sections" / "S1.1.md").write_text(
        "### S1.1 | Thin gate test\n\n"
        "ExampleLib is documented at [the primary doc](https://example.org/doc).\n",
        encoding="utf-8",
    )

    # 1. Thin fetch (< 800 chars) logs thin=True and prints THIN hint.
    thin_text = "Cookie banner. Enable JavaScript to view this page."
    r = run([sys.executable, FETCH, str(run_dir), "--section", "S1.1",
             "--stdin", "--url", "https://example.org/doc", "--store", str(store)], stdin=thin_text)
    assert r.returncode == 0, f"fetch thin failed: {r.stdout} {r.stderr}"
    assert "THIN" in r.stdout and "--stdin" in r.stdout, f"missing THIN hint: {r.stdout}"
    rows = [json.loads(line) for line in (run_dir / "fetch-log.jsonl").read_text().splitlines()]
    assert len(rows) == 1 and rows[0]["thin"] is True and rows[0]["chars"] == len(thin_text), rows

    # 2. check.py section rejects a citation whose only fetch is thin.
    c = run([sys.executable, CHECK, "section", str(run_dir), "S1.1"])
    assert c.returncode == 1, f"expected section fail on thin fetch: {c.stdout}"
    assert "thin fetch only" in c.stdout, f"unexpected message: {c.stdout}"

    # 3. Re-fetching with full text (>= 800 chars) logs thin=False and passes check.py section.
    full_text = ("ExampleLib full documentation paragraph with concrete benchmarks. " * 20).strip()
    assert len(full_text) >= 800
    r2 = run([sys.executable, FETCH, str(run_dir), "--section", "S1.1",
              "--stdin", "--url", "https://example.org/doc", "--store", str(store)], stdin=full_text)
    assert r2.returncode == 0, f"fetch full failed: {r2.stdout} {r2.stderr}"
    assert "THIN" not in r2.stdout, f"unexpected THIN hint on full page: {r2.stdout}"
    rows = [json.loads(line) for line in (run_dir / "fetch-log.jsonl").read_text().splitlines()]
    assert rows[-1]["thin"] is False and rows[-1]["chars"] == len(full_text), rows[-1]
    stored_path = Path(rows[-1]["path"])
    assert stored_path.read_text(encoding="utf-8") == full_text

    c2 = run([sys.executable, CHECK, "section", str(run_dir), "S1.1"])
    assert c2.returncode == 0, f"expected section pass after full fetch: {c2.stdout}"

    # 4. A later thin retry does not clobber the good stored text or break check.py section.
    r3 = run([sys.executable, FETCH, str(run_dir), "--section", "S1.1",
              "--stdin", "--url", "https://example.org/doc", "--store", str(store)], stdin=thin_text)
    assert r3.returncode == 0
    assert stored_path.read_text(encoding="utf-8") == full_text, "thin fetch clobbered full page"
    c3 = run([sys.executable, CHECK, "section", str(run_dir), "S1.1"])
    assert c3.returncode == 0, f"expected section pass when non-thin fetch exists: {c3.stdout}"

    # 5. Row with chars < 800 and no explicit thin field is still treated as thin.
    (run_dir / "sections" / "S1.1.md").write_text(
        "### S1.1 | Thin gate test\n\n"
        "ExampleLib is documented at [legacy](https://example.org/legacy).\n",
        encoding="utf-8",
    )
    with open(run_dir / "fetch-log.jsonl", "a", encoding="utf-8") as fh:
        fh.write(json.dumps({
            "url": "https://example.org/legacy",
            "final_url": "https://example.org/legacy",
            "section": "S1.1",
            "status": "ok",
            "chars": 120,
            "path": "/tmp/legacy.txt",
        }) + "\n")
    c4 = run([sys.executable, CHECK, "section", str(run_dir), "S1.1"])
    assert c4.returncode == 1 and "thin fetch only (120 chars" in c4.stdout, c4.stdout

print("ok: research-thin-fetch")
PY

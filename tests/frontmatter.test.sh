#!/bin/sh
# Every skill's frontmatter must parse as YAML, carry the AUTHORING.md §1 keys and keep its
# description to 15 words or fewer. A broken header loads silently: the harness falls back
# to the body's first line as the description. A nested SKILL.md under a skill also fails.
set -eu
command -v python3 >/dev/null || { echo "python3 not found"; exit 77; }
python3 -c 'import yaml' 2>/dev/null || { echo "PyYAML not installed"; exit 77; }
root=$(cd "$(dirname "$0")/.." && pwd)
python3 - "$root" <<'PY'
import pathlib, re, sys, yaml
bad = []
for f in sorted(pathlib.Path(sys.argv[1], "skills").glob("*/SKILL.md")):
    m = re.match(r"^---\n(.*?)\n---\n", f.read_text(encoding="utf-8"), re.S)
    if not m:
        bad.append(f"{f.parent.name}: no frontmatter block"); continue
    try:
        meta = yaml.safe_load(m.group(1))
    except yaml.YAMLError as e:
        bad.append(f"{f.parent.name}: YAML error: {str(e).splitlines()[0]}"); continue
    if meta.get("name") != f.parent.name:
        bad.append(f"{f.parent.name}: name must match the directory")
    for k in ("description", "allowed-tools"):
        if not isinstance(meta.get(k), str) or not meta[k].strip():
            bad.append(f"{f.parent.name}: '{k}' missing or not a string")
    words = len(str(meta.get("description") or "").split())
    if words > 15:
        bad.append(f"{f.parent.name}: description has {words} words; AUTHORING.md §1 caps it at 15")
    contract = meta.get("metadata") or {}
    for k in ("argument-hint", "entry", "exit", "writes"):
        if not isinstance(contract.get(k), str) or not contract[k].strip():
            bad.append(f"{f.parent.name}: metadata.{k} missing or not a string")
root = pathlib.Path(sys.argv[1], "skills")
for f in sorted(root.glob("*/*/**/SKILL.md")):
    bad.append(f"{f.relative_to(root)}: nested SKILL.md; an installer can register it as a command (AUTHORING.md §9)")
print("\n".join(bad) or "ok")
sys.exit(1 if bad else 0)
PY

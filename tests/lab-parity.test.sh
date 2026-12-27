#!/bin/sh
# Deterministic test for lab.py --parity-tier (N0/N1/N2) + frozen SHA-256 judge enforcement
set -eu

here=$(cd "$(dirname "$0")" && pwd)
lab="$here/../skills/lab-nt/bin/lab.py"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

cd "$tmp"
git init -q
git config user.email test@example.com
git config user.name test
mkdir -p src judge plan/lab/c1
echo "x = 1" > src/app.py
echo "print('judge ok')" > judge/verify.py
echo "# contract" > plan/lab/c1/contract.md
git add . && git commit -qm "init"

# Initialize campaign with N1 parity tier and locked judge script
python3 "$lab" init plan/lab/c1 --fence "src/**" --lock "judge/**" --experiments 5 --no-judge --no-holdout --parity-tier N1 | grep -q "parity tier N1"

# Predict + keep with looser N2 tier must REVERT (exit 4)
python3 "$lab" predict plan/lab/c1 e1 --proposer main --predicted 2.0 >/dev/null
rc=0
out=$(python3 "$lab" keep plan/lab/c1 --id e1 --gate pass --parity-tier N2 --base 1.0 1.0 1.0 --cand 2.0 2.0 2.0 --noise 0.05 2>&1) || rc=$?
[ "$rc" -eq 4 ]
echo "$out" | grep -q "looser than campaign contract N1"

# Predict + keep with matching N1 tier must KEEP (exit 0)
python3 "$lab" predict plan/lab/c1 e2 --proposer main --predicted 2.0 >/dev/null
python3 "$lab" keep plan/lab/c1 --id e2 --gate pass --parity-tier N1 --base 1.0 1.0 1.0 --cand 2.0 2.0 2.0 --noise 0.05 | grep -q "KEEP"

# Tampering with locked judge script must fail check + REVERT
echo "# tampered" >> judge/verify.py
python3 "$lab" predict plan/lab/c1 e3 --proposer main --predicted 3.0 >/dev/null
rc=0
out=$(python3 "$lab" keep plan/lab/c1 --id e3 --gate pass --parity-tier N0 --base 1.0 1.0 1.0 --cand 3.0 3.0 3.0 --noise 0.05 2>&1) || rc=$?
[ "$rc" -eq 4 ]
echo "$out" | grep -q "locked file changed: judge/verify.py"

echo "ok"

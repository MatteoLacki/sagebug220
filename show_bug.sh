#!/usr/bin/env bash
set -euo pipefail

SAGE="sage/target/release/sage"

# ── 1. Build SAGE if not already present ────────────────────────────────────
if [ ! -x "$SAGE" ]; then
    if ! command -v cargo &>/dev/null; then
        echo "ERROR: cargo (Rust) not found. Install from https://rustup.rs/ and re-run."
        exit 1
    fi
    echo "=== Cloning and building SAGE ==="
    git clone https://github.com/lazear/sage.git sage
    cd sage && cargo build --release && cd ..
fi

# ── 2. Run SAGE ──────────────────────────────────────────────────────────────
echo "=== Running SAGE ==="
mkdir -p out
"$SAGE" -f human.fasta --annotate-matches --output_directory out p12f15.json tiny.mgf

# ── 3. Show the bug ──────────────────────────────────────────────────────────
echo ""
echo "=== Max m/z peak present in tiny.mgf ==="
awk '/^[0-9]/ {if ($1+0 > max) max=$1+0} END {printf "%.3f\n", max}' tiny.mgf

echo ""
echo "=== Matched fragments with fragment_mz_experimental > 1600 ==="
echo "(header: psm_id / fragment_type / ordinal / charge / mz_calculated / mz_experimental / intensity)"
echo "(These experimental m/z values cannot exist in the input MGF — this is the bug)"
awk -F'\t' 'NR==1 || $6+0 > 1600' out/matched_fragments.sage.tsv

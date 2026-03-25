SAGE = sage/target/release/sage

all: run verify

# Clone and build SAGE from the main branch (requires Rust/cargo)
$(SAGE):
	git clone https://github.com/lazear/sage.git sage
	cd sage && cargo build --release

# Reproduce the bug
run: $(SAGE)
	mkdir -p out
	$(SAGE) -f human.fasta --annotate-matches --output_directory out p12f15.json tiny.mgf

# Show the discrepancy: max m/z in tiny.mgf vs fragment_mz_experimental reported by SAGE
verify: out/matched_fragments.sage.tsv
	@echo "=== Max m/z peak present in tiny.mgf ==="
	@awk '/^[0-9]/ {if ($$1+0 > max) max=$$1+0} END {printf "%.3f\n", max}' tiny.mgf
	@echo ""
	@echo "=== Matched fragments with fragment_mz_experimental > 1600 ==="
	@echo "(These experimental values cannot exist in the MGF — this is the bug)"
	@awk -F'\t' 'NR==1 || $$6+0 > 1600' out/matched_fragments.sage.tsv

clean:
	rm -rf out sage

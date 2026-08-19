MAIN=main
OUT_DIR=build
SCHOLAR=.scholar_cache/scholar_data.json
fetch=1

.PHONY: run watch scholar clean

# Builds $(OUT_DIR)/$(MAIN).pdf. The PDF is never tracked on main: CI publishes
# it to the "latest" GitHub release instead (see .github/workflows/ci.yml).
run: scholar
	mkdir -p $(OUT_DIR)
	typst compile $(MAIN).typ $(OUT_DIR)/$(MAIN).pdf

# Live preview: recompiles on every save.
watch: scholar
	mkdir -p $(OUT_DIR)
	typst watch $(MAIN).typ $(OUT_DIR)/$(MAIN).pdf

# Google Scholar metrics (citations, h-index, i10-index), read by main.typ as JSON.
# fetch=0 reuses the cached file (or fails loudly if there is none).
scholar:
ifeq ($(fetch), 1)
	python get_scholar_data.py
else
	@test -f $(SCHOLAR) || { echo "Missing $(SCHOLAR): run 'make scholar'"; exit 1; }
	@echo "Not fetching Google Scholar data (using cached $(SCHOLAR))"
endif

clean:
	rm -rf $(OUT_DIR)

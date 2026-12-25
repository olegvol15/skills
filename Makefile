.PHONY: check zip install

check:
	@scripts/check.sh

zip:
	@scripts/zip.sh

install:
	@./install.sh

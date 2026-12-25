.PHONY: build test lint msrv coverage ci-tools fixtures check clean install release-patch release-minor release-major

build:
	cargo build

test:
	cargo nextest run

lint:
	cargo fmt --check
	cargo clippy --all-targets -- -D warnings

# The rust-version Cargo.toml declares, checked with that exact toolchain.
MSRV := $(shell sed -n 's/^rust-version *= *"\(.*\)"/\1/p' Cargo.toml)

msrv:
	cargo +$(MSRV) check --locked --all-targets

fixtures:
	bash tests/create_fixtures.sh

# Coverage report (cobertura.xml) for Codecov; needs cargo-tarpaulin and the
# fixtures.
coverage:
	cargo tarpaulin --out xml

check: lint fixtures test

clean:
	cargo clean
	rm -f tests/fixtures/*.img

install:
	cargo install --path .

release-patch:
	vership bump patch

release-minor:
	vership bump minor

release-major:
	vership bump major

# Runner setup for the dependency-update job: the toolchain rust-toolchain.toml
# pins, as the default, and the cargo-nextest version .mise.toml pins.
TOOLCHAIN := $(shell sed -n 's/^channel *= *"\(.*\)"/\1/p' rust-toolchain.toml)
ci-tools:
	rustup toolchain install $(TOOLCHAIN) --profile minimal --component clippy,rustfmt
	rustup default $(TOOLCHAIN)
	cargo install cargo-nextest --version 0.9.143 --locked

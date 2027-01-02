# SPDX-License-Identifier: MPL-2.0
# Blocksmith: ATS2 today via C. patsopt typechecks (totality + dependent
# indices) and emits C; gcc builds the binary. Halo/Zig swap replaces the
# patsopt+gcc step only; src/blocksmith.sats is the seam.
#
# Toolchain: prover-images ats2 image (ATS2-Postiats 0.4.2, patsopt only,
# no patscc in that image), PATSHOME=/opt/ats2 in the image.
# Run from the repository root: ATS2 staload paths here are CWD-relative.
PATSOPT ?= patsopt
CC = gcc
PATSHOME ?= /opt/ats2

check:
	$(PATSOPT) --typecheck -s src/blocksmith.sats
	$(PATSOPT) --typecheck -d src/blocksmith.dats
	$(PATSOPT) --typecheck -d tests/test_blocksmith.dats

test: build/test_blocksmith
	./build/test_blocksmith

build/blocksmith_dats.c: src/blocksmith.sats src/blocksmith.dats
	mkdir -p build
	$(PATSOPT) -o $@ -d src/blocksmith.dats

build/test_blocksmith_dats.c: src/blocksmith.sats src/blocksmith.dats tests/test_blocksmith.dats
	mkdir -p build
	$(PATSOPT) -o $@ -d tests/test_blocksmith.dats

build/test_blocksmith: build/blocksmith_dats.c build/test_blocksmith_dats.c
	$(CC) -DATS_MEMALLOC_LIBC -I$(PATSHOME) -I$(PATSHOME)/ccomp/runtime -o $@ $^

clean:
	rm -f build/test_blocksmith build/blocksmith_dats.c build/test_blocksmith_dats.c

.PHONY: check test clean

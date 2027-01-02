# Build receipt — first slice, 28/12/2026

## Toolchain inspection

- hyperpolymath/ats2-halo (read-only): architecture names patsopt as
  final gate, no bypass. One contents read was flagged by an
  execution-risk check and not processed further.
- Local ats2-halo docs: design only, no installed toolchain.
- This machine: Ubuntu 24.04, gcc present, **patsopt/patscc absent**,
  no ats2 package in apt lists, `apt-get update` hung and was killed.

## Evidence

- ATS2 kernel written: `src/blocksmith.sats`, `src/blocksmith.dats`,
  fixtures `tests/test_blocksmith.dats`, `Makefile` (patscc -> C -> gcc).
- **ATS2 compile NOT yet evidenced**: `make check` fails
  `patsopt: No such file or directory` (Error 127). No claim made.
- Logic validated by labelled C99 reference mirror
  (`tests/reference_mirror.c`, same fixtures/semantics):
  gcc -Wall -Wextra clean, **8/8 PASS, failures 0, exit 0**:
  exact pin ok; unknown-action; widened-permission; wrong-trope;
  sha-mismatch; bad-sha; derived lock sorted; poisoned derivation
  fails closed (empty lock).

## Blocker / next step

Install ATS2 (patsopt/patscc) on this machine or run `make test`
where the estate ATS2 setup lives, then record ATS2 version, command,
exit code here. Until then the kernel is source-complete,
logic-validated, compile-unproven.

## ATS2 compile receipt — 02/01/2027

Toolchain, per the proven/prover-images-first rule: `hyperpolymath/proven`
has no patsopt (code search, 0 hits); `stuff-of-awe/prover-images` has an
ats2 image (`build/container/ats2/Containerfile`, ATS2-Postiats 0.4.2).
Pulled the precompiled package anonymously from
`ghcr.io/hyperpolymath/prover-images/ats2:sha-6b569620ad668e785b59d96f6611f52c351ca63a`,
manifest digest
`sha256:0f90230994ee7209b82760b29548f3cb6411770f8a8e92cb55935a16f9564f57`
(the `stuff-of-awe` namespace returned 403 DENIED). No container runtime
on this VM (no podman/docker), so the OCI layers were fetched via the
registry API, sha256-verified against the manifest, and the precompiled
`/opt/ats2` tree extracted; `patsopt --version` ->
`ATS/Postiats version 0.4.2`. The image ships patsopt only, no patscc,
so the build is patsopt (ATS2 -> C) + gcc 13.3.0. Build provenance
attestation for this digest was not verified.

Result: `make check` exit 0 (sats + kernel dats + test dats typecheck);
`make test` exit 0, **8/8 PASS, failures 0** from the ATS2-compiled
binary: exact pin ok; unknown-action; widened-permission; wrong-trope;
sha-mismatch; bad-sha; derived lock sorted; poisoned derivation fails
closed. Negative control: a mutated kernel (`Ok () + 1`) fails
typecheck, exit 1, so the check is not vacuous. The old Makefile
`check` target was vacuous (`patsopt --typecheck <file>` ignores the
bare filename with a warning and exits 0); fixed to `--typecheck -d/-s`.

Compile blockers fixed, semantics unchanged: `string(n)` index on
`sha_scan` + `g1ofg0`/`i2sz(40)` in `sha40_valid`; `List0(entry)`
(`List` is `[n:int]`, length sign unknown) in the interface and helpers;
length indices + termination metrics on `insert_sorted`/`sort_entries`;
`#define ATS_DYNLOADFLAG 0` in the kernel (link error otherwise);
test staload paths `src/blocksmith.{sats,dats}` (run from repo root),
`ref<int>` failure counter, `val () =` declarations in `main0`,
`(exit (1) : void)`, and the sorted-lock fixture as an exact
two-element pattern check (ATS2 string append returns a linear
`Strptr1`; no unsafe cast used).

(* SPDX-License-Identifier: MPL-2.0 *)
(* Blocksmith fixtures: deterministic derivation and fail-closed cases.
   Exit 0 only when every expectation holds. *)
#include "share/atspre_staload.hats"
staload "src/blocksmith.sats"
staload _ = "src/blocksmith.dats"

val sha_checkout = "11bd71901bbe5b1630ceea73d27597364c9af683"
val sha_scan     = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
val sha_test     = "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"

val registry =
  list_cons (Entry ("actions/checkout", sha_checkout, "v4", 1, TropeCheckout ()),
  list_cons (Entry ("estate/secret-scan", sha_scan, "v1", 1, TropeSecretScan ()),
  list_cons (Entry ("estate/run-tests", sha_test, "v2", 1, TropeTest ()),
  list_nil ())))

val failures = ref<int> (0)

fun expect (label: string, req: entry, want: string): void =
  let val got = verdict_name (check_one (registry, req)) in
    if got = want
      then println! ("PASS ", label, " -> ", got)
      else (failures[] := failures[] + 1;
            println! ("FAIL ", label, " -> ", got, " want ", want))
  end

(* Exact sorted-lock check: precisely these two entries, in this order.
   (ATS2 string append returns a linear Strptr1; a pattern check is
   stronger than comparing a joined string and needs no unsafe cast.) *)
fun lock_is_sorted_pair (xs: List0(entry)): bool =
  case+ xs of
  | list_cons (Entry (n1, _, _, _, _),
      list_cons (Entry (n2, _, _, _, _), list_nil ())) =>
      n1 = "actions/checkout" && n2 = "estate/run-tests"
  | _ => false

implement main0 () = {
  val () = expect ("exact pin", Entry ("actions/checkout", sha_checkout, "v4", 1, TropeCheckout ()), "ok")
  val () = expect ("unknown action", Entry ("evil/action", sha_scan, "v9", 1, TropeTest ()), "unknown-action")
  val () = expect ("widened permission", Entry ("estate/secret-scan", sha_scan, "v1", 3, TropeSecretScan ()), "widened-permission")
  val () = expect ("wrong trope: scan as publish", Entry ("estate/secret-scan", sha_scan, "v1", 1, TropePublish ()), "wrong-trope")
  val () = expect ("sha mismatch", Entry ("actions/checkout", sha_scan, "v4", 1, TropeCheckout ()), "sha-mismatch")
  val () = expect ("bad sha shape", Entry ("actions/checkout", "v4", "v4", 1, TropeCheckout ()), "bad-sha")

  val reqs =
    list_cons (Entry ("estate/run-tests", sha_test, "v2", 1, TropeTest ()),
    list_cons (Entry ("actions/checkout", sha_checkout, "v4", 1, TropeCheckout ()),
    list_nil ()))
  val lock = derive (registry, reqs)
  val () = if lock_is_sorted_pair (lock)
             then println! ("PASS derived lock sorted -> actions/checkout,estate/run-tests")
             else (failures[] := failures[] + 1; println! ("FAIL derived lock sorted"))

  val poisoned =
    list_cons (Entry ("estate/secret-scan", sha_scan, "v1", 7, TropeSecretScan ()), reqs)
  val () = if list_is_nil (derive (registry, poisoned))
             then println! ("PASS poisoned derivation fails closed -> empty lock")
             else (failures[] := failures[] + 1; println! ("FAIL poisoned derivation produced a lock"))

  val () = println! ("failures: ", failures[])
  val () = if failures[] > 0 then (exit (1) : void) else ()
}

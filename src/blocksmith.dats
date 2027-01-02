(* SPDX-License-Identifier: MPL-2.0 *)
(* Blocksmith kernel: typed registry, deterministic derivation,
   fail-closed checker. ATS2 today via C; halo/Zig swap seam is the
   .sats interface plus the entry/verdict datatypes (see README). *)

#define ATS_DYNLOADFLAG 0 (* no top-level values: no dynloading *)
#include "share/atspre_staload.hats"
staload "./blocksmith.sats"

implement trope_code (t) =
  case+ t of
  | TropeCheckout () => 0
  | TropeSecretScan () => 1
  | TropeTest () => 2
  | TropePublish () => 3

(* bit b (1,2,4) set in x, by arithmetic: no bitwise operators needed *)
fun bit_set (x: int, b: int): bool = ((x / b) mod 2) = 1

implement perm_subset (req, allowed) =
  (if bit_set (req, 1) then bit_set (allowed, 1) else true) &&
  (if bit_set (req, 2) then bit_set (allowed, 2) else true) &&
  (if bit_set (req, 4) then bit_set (allowed, 4) else true)

fun is_hex (c: char): bool =
  (c >= '0' && c <= '9') || (c >= 'a' && c <= 'f')

fun sha_scan {n:nat} (s: string(n), n: int n, i: natLte n): bool =
  if i = n then true
  else is_hex (string_get_at (s, i)) && sha_scan (s, n, i + 1)

implement sha40_valid (s) =
  let val s1 = g1ofg0 (s) val n = string_length (s1) in
    if n = i2sz (40) then sha_scan (s1, 40, 0) else false
  end

implement verdict_name (v) =
  case+ v of
  | Ok () => "ok"
  | UnknownAction () => "unknown-action"
  | WidenedPermission () => "widened-permission"
  | WrongTrope () => "wrong-trope"
  | ShaMismatch () => "sha-mismatch"
  | BadSha () => "bad-sha"

fun find_entry (registry: List0(entry), name: string): Option(entry) =
  case+ registry of
  | list_nil () => None ()
  | list_cons (e, rest) =>
      let val+ Entry (n, _, _, _, _) = e in
        if n = name then Some (e) else find_entry (rest, name)
      end

implement check_one (registry, req) =
  let val+ Entry (name, sha, _ver, perm, trope) = req in
    if ~sha40_valid (sha) then BadSha ()
    else
      case+ find_entry (registry, name) of
      | None () => UnknownAction ()
      | Some (Entry (_, rsha, _, rperm, rtrope)) =>
          if sha != rsha then ShaMismatch ()
          else if trope_code (trope) != trope_code (rtrope) then WrongTrope ()
          else if ~perm_subset (perm, rperm) then WidenedPermission ()
          else Ok ()
  end

fun all_ok (registry: List0(entry), reqs: List0(entry)): bool =
  case+ reqs of
  | list_nil () => true
  | list_cons (r, rest) =>
      (case+ check_one (registry, r) of Ok () => all_ok (registry, rest) | _ => false)

fun entry_name (e: entry): string = let val+ Entry (n, _, _, _, _) = e in n end

fun insert_sorted {n:nat} .<n>. (e: entry, xs: list(entry, n)): list(entry, n+1) =
  case+ xs of
  | list_nil () => list_cons (e, list_nil ())
  | list_cons (x, rest) =>
      if entry_name (e) <= entry_name (x)
        then list_cons (e, xs)
        else list_cons (x, insert_sorted (e, rest))

fun sort_entries {n:nat} .<n>. (xs: list(entry, n)): list(entry, n) =
  case+ xs of
  | list_nil () => list_nil ()
  | list_cons (x, rest) => insert_sorted (x, sort_entries (rest))

implement derive (registry, reqs) =
  if all_ok (registry, reqs) then sort_entries (reqs) else list_nil ()

(* SPDX-License-Identifier: MPL-2.0 *)
(* Blocksmith kernel interface.
   Derived lock, never hand-maintained: a typed registry is the only
   source of truth; the generator derives the lock deterministically;
   the checker fails closed on unknown, widened, or wrong-role pins. *)

(* Trope: the role an action plays. A right pin in the wrong role is
   rejected: a secret-scan must not silently become a publisher. *)
datatype trope =
  | TropeCheckout
  | TropeSecretScan
  | TropeTest
  | TropePublish

(* Permission set as a bitmask over three capabilities.
   read = 1, write = 2, id-token = 4. Subset is the only widening test. *)
typedef perm = int

(* One registry entry / one request. SHA and version are distinct
   string roles, validated separately; neither is interchangeable. *)
datatype entry =
  | Entry of (string(*name*), string(*sha40*), string(*version*), perm, trope)

datatype verdict =
  | Ok
  | UnknownAction
  | WidenedPermission
  | WrongTrope
  | ShaMismatch
  | BadSha

fun trope_code (t: trope): int
fun perm_subset (req: perm, allowed: perm): bool
fun sha40_valid (s: string): bool
fun verdict_name (v: verdict): string
fun check_one (registry: List0(entry), req: entry): verdict
fun derive (registry: List0(entry), reqs: List0(entry)): List0(entry)
  (* Returns the derived lock, sorted by name, only when every request
     checks Ok; otherwise the empty list. Fail closed, never partial. *)

import Principal "mo:core/Principal";

// Offset/limit paging + (owner, canisterId) filtering for the admin table
// queries (2026-08-13 design). Pure: main.mo owns the map walking, this owns
// the arithmetic and the predicate, so both can be tested without a replica.
module {
  public type Filter = { owner : ?Principal; canisterId : ?Principal };

  // Half-open window [start, start + count) into the matched set.
  public type Window = { start : Nat; count : Nat };

  // Clamp a caller-supplied (offset, limit) against the matched `total` and the
  // server's own `maxLimit`. An offset at or past the end yields an empty
  // window anchored at `total` rather than trapping — a stale page number from
  // the UI must degrade to an empty page, and `start` must stay a legal slice
  // index for the caller.
  public func window(total : Nat, offset : Nat, limit : Nat, maxLimit : Nat) : Window {
    if (offset >= total) return { start = total; count = 0 };
    let capped = if (limit > maxLimit) maxLimit else limit;
    let remaining : Nat = total - offset;
    { start = offset; count = if (capped > remaining) remaining else capped };
  };

  // A null field matches anything; both set means both must match.
  public func matches(f : Filter, owner : Principal, canisterId : Principal) : Bool {
    let ownerOk = switch (f.owner) { case null { true }; case (?p) { p == owner } };
    let canisterOk = switch (f.canisterId) { case null { true }; case (?p) { p == canisterId } };
    ownerOk and canisterOk;
  };
};

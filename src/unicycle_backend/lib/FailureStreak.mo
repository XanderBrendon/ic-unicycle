import Types "../types";

// Consecutive-failure tracking for tracked canisters (2026-08-11 design).
//
// A canister that can never be serviced — an owner who never funded the deposit
// subaccount, or a blackhole removed from the controllers — otherwise fails on
// every 4-hour sweep forever. Each servicing attempt yields exactly ONE verdict
// per (owner, canister); main.mo counts them and auto-suspends at the threshold.
//
// INVARIANTS:
//   * readVerdict returns #neutral whenever a top-up will actually be attempted,
//     so a single sweep firing can never score the same entry twice.
//   * a suspended entry always yields #neutral, which makes auto-suspension
//     unreachable for an entry already suspended — it can therefore never reset
//     someone's 60-day deadline as an implicit "Extend".
//   * trips is false for every count when threshold == 0 (the kill switch).
module {
  public type Verdict = { #failure; #success; #neutral };

  // Read-stage verdict. `reading` is null when the cycle read failed.
  //
  // Takes no `now`, unlike Tracking.classifyForTopUp: an unexpired suspension
  // skips and an expired one removes the entry, and both are #neutral, so the
  // clock cannot change the answer.
  public func readVerdict(cfg : Types.CanisterConfig, reading : ?Nat) : Verdict {
    switch (cfg.suspendedUntil) {
      case (?_) { #neutral };
      case null {
        switch (reading) {
          case null { #failure };
          // Below threshold a top-up follows in this same firing and ITS outcome
          // is the verdict; scoring here as well would double-count.
          case (?cycles) {
            if (cycles < cfg.minCycleBalance) { #neutral } else { #success };
          };
        };
      };
    };
  };

  // Top-up-stage verdict. `#deferred` is neither success nor failure: the
  // funding leg worked and no withdraw was attempted (see Types.TopUp).
  public func topUpVerdict(result : { #ok : Nat; #err : Text; #deferred : Text }) : Verdict {
    switch (result) {
      case (#ok _) { #success };
      case (#err _) { #failure };
      case (#deferred _) { #neutral };
    };
  };

  public func apply(current : Nat, v : Verdict) : Nat {
    switch (v) {
      case (#failure) { current + 1 };
      case (#success) { 0 };
      case (#neutral) { current };
    };
  };

  // `threshold == 0` disables auto-suspension, so the feature can be switched
  // off through adminSetTunable without a redeploy.
  public func trips(next : Nat, threshold : Nat) : Bool {
    threshold > 0 and next >= threshold;
  };

  // The suspension deadline if this entry was AUTO-suspended, else null. Nothing
  // stores why an entry is suspended, but the streak tells: auto-suspension
  // fires at the threshold, a suspended entry scores only #neutral so the
  // streak stays there, and only lifting the suspension clears it. A manual
  // suspension never reaches the threshold (it would have auto-suspended
  // first). Raising the threshold later hides older auto-suspensions; 0 hides
  // all of them.
  public func autoSuspendedUntil(cfg : Types.CanisterConfig, streak : Nat, threshold : Nat) : ?Nat {
    switch (cfg.suspendedUntil) {
      case (?until) { if (trips(streak, threshold)) { ?until } else { null } };
      case null { null };
    };
  };
}

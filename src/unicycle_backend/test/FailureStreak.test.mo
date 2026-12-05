import { test } "mo:test";
import FailureStreak "../lib/FailureStreak";
import Types "../types";

func cfg(minCycleBalance : Nat, suspendedUntil : ?Nat) : Types.CanisterConfig {
  {
    minCycleBalance;
    cycleTopUpAmount = 1_000;
    suspendedUntil;
    nickname = null;
    snsRoot = null;
  };
};

let live = cfg(1_000, null);
let suspended = cfg(1_000, ?123_456);

test("readVerdict: a suspended entry is always neutral", func() {
  assert FailureStreak.readVerdict(suspended, null) == #neutral;
  assert FailureStreak.readVerdict(suspended, ?0) == #neutral;
  assert FailureStreak.readVerdict(suspended, ?9_999) == #neutral;
});

test("readVerdict: a failed read is a failure", func() {
  assert FailureStreak.readVerdict(live, null) == #failure;
});

test("readVerdict: below threshold defers to the top-up outcome", func() {
  assert FailureStreak.readVerdict(live, ?999) == #neutral;
  assert FailureStreak.readVerdict(live, ?0) == #neutral;
});

test("readVerdict: at or above threshold is a success", func() {
  assert FailureStreak.readVerdict(live, ?1_000) == #success;
  assert FailureStreak.readVerdict(live, ?5_000) == #success;
});

test("topUpVerdict: ok resets, err fails, deferred is neutral", func() {
  assert FailureStreak.topUpVerdict(#ok 42) == #success;
  assert FailureStreak.topUpVerdict(#err "no funds") == #failure;
  assert FailureStreak.topUpVerdict(#deferred "still settling") == #neutral;
});

test("apply: increments, zeroes, or leaves alone", func() {
  assert FailureStreak.apply(3, #failure) == 4;
  assert FailureStreak.apply(3, #success) == 0;
  assert FailureStreak.apply(3, #neutral) == 3;
  assert FailureStreak.apply(0, #success) == 0;
});

test("trips: fires at the threshold, not before", func() {
  assert not FailureStreak.trips(4, 5);
  assert FailureStreak.trips(5, 5);
  assert FailureStreak.trips(6, 5);
});

test("trips: threshold 0 disables auto-suspension entirely", func() {
  assert not FailureStreak.trips(0, 0);
  assert not FailureStreak.trips(5, 0);
  assert not FailureStreak.trips(1_000, 0);
});

// The headline requirement: four failures then a success starts clean, and it
// takes five MORE to trip rather than one.
test("four failures then a success resets the streak", func() {
  var n = 0;
  n := FailureStreak.apply(n, #failure);
  n := FailureStreak.apply(n, #failure);
  n := FailureStreak.apply(n, #failure);
  n := FailureStreak.apply(n, #failure);
  assert n == 4;
  assert not FailureStreak.trips(n, 5);
  n := FailureStreak.apply(n, #success);
  assert n == 0;
  n := FailureStreak.apply(n, #failure);
  assert n == 1;
  assert not FailureStreak.trips(n, 5);
});

// The streak spans the read/top-up boundary: it is one counter, not two.
test("two failed reads then three failed top-ups trips at five", func() {
  var n = 0;
  n := FailureStreak.apply(n, FailureStreak.readVerdict(live, null));
  n := FailureStreak.apply(n, FailureStreak.readVerdict(live, null));
  n := FailureStreak.apply(n, FailureStreak.topUpVerdict(#err "a"));
  n := FailureStreak.apply(n, FailureStreak.topUpVerdict(#err "b"));
  assert not FailureStreak.trips(n, 5);
  n := FailureStreak.apply(n, FailureStreak.topUpVerdict(#err "c"));
  assert n == 5;
  assert FailureStreak.trips(n, 5);
});

test("autoSuspendedUntil: suspended with the streak at the threshold", func() {
  assert FailureStreak.autoSuspendedUntil(suspended, 5, 5) == ?123_456;
  assert FailureStreak.autoSuspendedUntil(suspended, 7, 5) == ?123_456;
  assert FailureStreak.autoSuspendedUntil(suspended, 4, 5) == null; // manual suspension
  assert FailureStreak.autoSuspendedUntil(live, 5, 5) == null; // not suspended
  assert FailureStreak.autoSuspendedUntil(suspended, 5, 0) == null; // kill switch
});

// A deferred top-up in the middle of a failing run neither helps nor hurts.
test("a deferred top-up does not break a failing run", func() {
  var n = 4;
  n := FailureStreak.apply(n, FailureStreak.topUpVerdict(#deferred "queued"));
  assert n == 4;
  assert not FailureStreak.trips(n, 5);
});

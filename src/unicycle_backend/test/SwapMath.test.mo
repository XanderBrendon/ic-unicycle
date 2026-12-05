import { test } "mo:test";
import Principal "mo:core/Principal";
import SwapMath "../lib/SwapMath";

test("proportionalShare floors; group==0 -> 0", func() {
  assert SwapMath.proportionalShare(100, 30, 100) == 30;
  assert SwapMath.proportionalShare(100, 1, 3) == 33;
  assert SwapMath.proportionalShare(100, 1, 0) == 0;
});

test("overPurchaseTarget = groupDemand*110/100 + n*fee", func() {
  assert SwapMath.overPurchaseTarget(1_000, 3, 10) == 1_100 + 30;
});

test("quoteInvert = seed*target/quoted", func() {
  assert SwapMath.quoteInvert(10, 1_000, 100) == 100;
});

test("expectedTcyclesOut = amountIcpE8s * xpe", func() {
  assert SwapMath.expectedTcyclesOut(100_000_000, 4_000) == 400_000_000_000;
});

test("expectedIcpOut = tcyclesIn / xpe; xpe==0 -> 0", func() {
  assert SwapMath.expectedIcpOut(400_000_000_000, 4_000) == 100_000_000;
  assert SwapMath.expectedIcpOut(123, 0) == 0;
});

test("slippageFloor keeps (1 - bps/10_000); >=10_000 -> 0", func() {
  assert SwapMath.slippageFloor(1_000_000, 300) == 970_000; // 3% off
  assert SwapMath.slippageFloor(1_000_000, 0) == 1_000_000; // no haircut
  assert SwapMath.slippageFloor(1_000_000, 10_000) == 0; // trap-free at the edge
  assert SwapMath.slippageFloor(1_000_000, 20_000) == 0; // and beyond
});

test("mintIcpNeeded ceil-divides; xpe==0 -> 0", func() {
  assert SwapMath.mintIcpNeeded(100, 10) == 10;
  assert SwapMath.mintIcpNeeded(101, 10) == 11;
  assert SwapMath.mintIcpNeeded(100, 0) == 0;
});

test("chooseRoute: both ok -> mint iff xpe*in > target (strict)", func() {
  switch (SwapMath.chooseRoute(#ok 10, #ok 11, 100)) { case (#mint x) { assert x == 11 }; case _ { assert false } };
  switch (SwapMath.chooseRoute(#ok 10, #ok 10, 100)) { case (#swap) {}; case _ { assert false } };
});

test("chooseRoute: pool err + rate ok -> mint iff xpe>0 else none", func() {
  switch (SwapMath.chooseRoute(#err "down", #ok 5, 100)) { case (#mint x) { assert x == 5 }; case _ { assert false } };
  switch (SwapMath.chooseRoute(#err "down", #ok 0, 100)) { case (#none _) {}; case _ { assert false } };
});

test("chooseRoute: rate err + pool ok -> swap; both err -> none", func() {
  switch (SwapMath.chooseRoute(#ok 10, #err "cmc", 100)) { case (#swap) {}; case _ { assert false } };
  switch (SwapMath.chooseRoute(#err "p", #err "c", 100)) { case (#none _) {}; case _ { assert false } };
});

test("poolUsableBy: available, or paused but caller whitelisted", func() {
  let me = Principal.fromText("2ccdl-vaaaa-aaaan-q6h5a-cai");
  let other = Principal.fromText("rkp4c-7iaaa-aaaaa-aaaca-cai");
  assert SwapMath.poolUsableBy({ available = true; whiteList = [] }, me);
  assert not SwapMath.poolUsableBy({ available = false; whiteList = [] }, me);
  assert not SwapMath.poolUsableBy({ available = false; whiteList = [other] }, me);
  assert SwapMath.poolUsableBy({ available = false; whiteList = [other, me] }, me);
});

test("splitWithRemainder sums to total; last absorbs remainder", func() {
  let s = SwapMath.splitWithRemainder([1, 1, 1], 100);
  assert s.size() == 3;
  assert s[0] + s[1] + s[2] == 100;
  assert s[2] == 100 - s[0] - s[1];
  assert SwapMath.splitWithRemainder([], 100) == [];
  let z = SwapMath.splitWithRemainder([0, 0], 50);
  assert z[0] == 0 and z[1] == 50;
});

test("serviceFee = amount*bps/10000; bps==0 -> 0", func() {
  assert SwapMath.serviceFee(1_000_000, 1_000) == 100_000;
  assert SwapMath.serviceFee(1_000_000, 0) == 0;
});

test("directTopUpNeeded = amount + fee + 2*ledgerFee; deficit saturates", func() {
  assert SwapMath.directTopUpNeeded(100, 5, 10) == 100 + 5 + 20;
  assert SwapMath.deficit(125, 100) == 25;
  assert SwapMath.deficit(50, 100) == 0;
});

test("drawFromBalance: pot covers the draw -> no deficit, pot shrinks", func() {
  let (d, rest) = SwapMath.drawFromBalance(30, 100);
  assert d == 0 and rest == 70;
  let (d2, rest2) = SwapMath.drawFromBalance(100, 100); // exact
  assert d2 == 0 and rest2 == 0;
});

test("drawFromBalance: pot short -> deficit is the shortfall, pot empties", func() {
  let (d, rest) = SwapMath.drawFromBalance(125, 100);
  assert d == 25 and rest == 0;
  let (d2, rest2) = SwapMath.drawFromBalance(50, 0);
  assert d2 == 50 and rest2 == 0;
});

// The bug this exists for: one owner's canisters share ONE deposit subaccount,
// so subtracting the same balance from every candidate under-buys the group
// swap by (k-1)*balance and leaves the last candidates short. Drawing the pot
// down makes the deficits sum to exactly (sum of needs - balance).
test("drawFromBalance: sequential draws sum to (total need - shared balance)", func() {
  let needs = [100, 200, 300]; // 600 total against a 250 pot -> 350 to buy
  var pot : Nat = 250;
  var totalDeficit : Nat = 0;
  for (need in needs.vals()) {
    let (d, rest) = SwapMath.drawFromBalance(need, pot);
    totalDeficit += d;
    pot := rest;
  };
  assert totalDeficit == 350;
});

test("harvestThresholdPrecheck: TCYCLES leg alone clears -> #meets (no rate needed)", func() {
  switch (SwapMath.harvestThresholdPrecheck(100, 0, 100)) { case (#meets) {}; case _ { assert false } }; // exactly at threshold
  switch (SwapMath.harvestThresholdPrecheck(150, 5, 100)) { case (#meets) {}; case _ { assert false } }; // over, ICP owed irrelevant
});

test("harvestThresholdPrecheck: below threshold with no ICP owed -> #below", func() {
  switch (SwapMath.harvestThresholdPrecheck(99, 0, 100)) { case (#below) {}; case _ { assert false } };
});

test("harvestThresholdPrecheck: below on TCYCLES but ICP owed -> #needsRate", func() {
  switch (SwapMath.harvestThresholdPrecheck(50, 1, 100)) { case (#needsRate) {}; case _ { assert false } };
});

test("lpDeltaSwap: balanced or empty -> none", func() {
  switch (SwapMath.lpDeltaSwap(1_000, 10, 1_000, 300, 1, 1)) { case (#none) {}; case _ { assert false } };
  switch (SwapMath.lpDeltaSwap(0, 0, 0, 300, 1, 1)) { case (#none) {}; case _ { assert false } };
});

test("lpDeltaSwap: tc-heavy -> tcToIcp of half the delta, shaved by bias", func() {
  // delta = 1_000_000, half = 500_000, bias 0 -> exactly half
  switch (SwapMath.lpDeltaSwap(1_000_000, 0, 0, 0, 1, 1)) { case (#tcToIcp n) { assert n == 500_000 }; case _ { assert false } };
  // bias 300 bps -> 500_000 * 9_700 / 10_000 = 485_000
  switch (SwapMath.lpDeltaSwap(1_000_000, 0, 0, 300, 1, 1)) { case (#tcToIcp n) { assert n == 485_000 }; case _ { assert false } };
  // bias >= 10_000 -> amount 0 -> none (trap-free, mirrors slippageFloor)
  switch (SwapMath.lpDeltaSwap(1_000_000, 0, 0, 10_000, 1, 1)) { case (#none) {}; case _ { assert false } };
});

test("lpDeltaSwap: icp-heavy -> icpToTc in native units, inflated by bias, capped", func() {
  // tc=0, icp=800 units worth 1_000_000 TC: half delta = 500_000 TC-worth
  // bias 0: icpIn = 800 * 500_000 / 1_000_000 = 400
  switch (SwapMath.lpDeltaSwap(0, 800, 1_000_000, 0, 1, 1)) { case (#icpToTc n) { assert n == 400 }; case _ { assert false } };
  // bias 300: valTc = 515_000 -> icpIn = 800 * 515_000 / 1_000_000 = 412
  switch (SwapMath.lpDeltaSwap(0, 800, 1_000_000, 300, 1, 1)) { case (#icpToTc n) { assert n == 412 }; case _ { assert false } };
  // absurd bias can never swap more than we hold
  switch (SwapMath.lpDeltaSwap(0, 800, 1_000_000, 9_999, 1, 1)) { case (#icpToTc n) { assert n <= 800 }; case _ { assert false } };
});

test("lpDeltaSwap: below min floors -> none", func() {
  // tc-heavy but half-delta (500) below minTcIn 1_000
  switch (SwapMath.lpDeltaSwap(1_000, 0, 0, 0, 1_000, 1)) { case (#none) {}; case _ { assert false } };
  // icp-heavy but icpIn (400) below minIcpIn 500
  switch (SwapMath.lpDeltaSwap(0, 800, 1_000_000, 0, 1, 500)) { case (#none) {}; case _ { assert false } };
});

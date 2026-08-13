import { test } "mo:test";
import Principal "mo:core/Principal";
import AdminPage "../lib/AdminPage";

let alice = Principal.fromText("aaaaa-aa");
let bob = Principal.fromText("2vxsx-fae");
let can = Principal.fromText("rrkah-fqaaa-aaaaa-aaaaq-cai");
let other = Principal.fromText("ryjl3-tyaaa-aaaaa-aaaba-cai");

let noFilter : AdminPage.Filter = { owner = null; canisterId = null };

test(
  "window: a full page inside the set",
  func() {
    assert AdminPage.window(100, 0, 25, 200) == { start = 0; count = 25 };
    assert AdminPage.window(100, 25, 25, 200) == { start = 25; count = 25 };
  },
);

test(
  "window: the last page is short",
  func() {
    assert AdminPage.window(100, 90, 25, 200) == { start = 90; count = 10 };
  },
);

test(
  "window: an offset at or past the end is an empty page, not a trap",
  func() {
    assert AdminPage.window(100, 100, 25, 200) == { start = 100; count = 0 };
    assert AdminPage.window(100, 500, 25, 200) == { start = 100; count = 0 };
    assert AdminPage.window(0, 0, 25, 200) == { start = 0; count = 0 };
  },
);

test(
  "window: limit is clamped to maxLimit",
  func() {
    assert AdminPage.window(1_000, 0, 5_000, 200) == { start = 0; count = 200 };
    assert AdminPage.window(50, 0, 5_000, 200) == { start = 0; count = 50 };
  },
);

test(
  "window: a zero limit yields an empty page",
  func() {
    assert AdminPage.window(100, 10, 0, 200) == { start = 10; count = 0 };
  },
);

test(
  "matches: an empty filter matches everything",
  func() {
    assert AdminPage.matches(noFilter, alice, can);
    assert AdminPage.matches(noFilter, bob, other);
  },
);

test(
  "matches: owner-only filter",
  func() {
    let f : AdminPage.Filter = { owner = ?alice; canisterId = null };
    assert AdminPage.matches(f, alice, can);
    assert AdminPage.matches(f, alice, other);
    assert not AdminPage.matches(f, bob, can);
  },
);

test(
  "matches: canister-only filter",
  func() {
    let f : AdminPage.Filter = { owner = null; canisterId = ?can };
    assert AdminPage.matches(f, alice, can);
    assert AdminPage.matches(f, bob, can);
    assert not AdminPage.matches(f, alice, other);
  },
);

test(
  "matches: both fields must match when both are set",
  func() {
    let f : AdminPage.Filter = { owner = ?alice; canisterId = ?can };
    assert AdminPage.matches(f, alice, can);
    assert not AdminPage.matches(f, alice, other);
    assert not AdminPage.matches(f, bob, can);
  },
);

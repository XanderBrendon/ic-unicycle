import Principal "mo:core/Principal";
import Blob "mo:core/Blob";
import Array "mo:core/Array";
import Nat "mo:core/Nat";
import Text "mo:core/Text";
import Nat8 "mo:core/Nat8";
import Nat64 "mo:core/Nat64";
import Result "mo:core/Result";
import Map "mo:core/Map";
import Set "mo:core/Set";
import Iter "mo:core/Iter";
import List "mo:core/List";
import Time "mo:core/Time";
import Timer "mo:core/Timer";
import Error "mo:core/Error";
import Int "mo:core/Int";
import Order "mo:core/Order";
import Runtime "mo:core/Runtime";
import Cycles "mo:core/Cycles";
import Prim "mo:⛔";
import ICRC2 "icrc2";
import ICRC1 "icrc1";
import CyclesLedger "cycles_ledger";
import Types "types";
import Durations "lib/Durations";
import Subaccount "lib/Subaccount";
import SnsCanisters "lib/SnsCanisters";
import Tokens "lib/Tokens";
import Errors "lib/Errors";
import Settings "lib/Settings";
import Tracking "lib/Tracking";
import FailureStreak "lib/FailureStreak";
import ReadRoute "lib/ReadRoute";
import Loyalty "lib/Loyalty";
import SwapMath "lib/SwapMath";
import History "lib/History";
import DrainDetection "lib/DrainDetection";
import Report "lib/Report";
import NumFmt "lib/NumFmt";
import RateLimit "lib/RateLimit";
import TokenBucket "lib/TokenBucket";
import BatchTrack "lib/BatchTrack";
import AdminPage "lib/AdminPage";
import Tunables "lib/Tunables";
import SnsWithdraw "lib/SnsWithdraw";
import SnsDeregister "lib/SnsDeregister";
import SnsPropose "lib/SnsPropose";

persistent actor class Unicycle(
  blackholeCanisterId : Principal,
  icpSwapPoolId : Principal,
  snsWasmCanisterId : Principal,
  cmcCanisterId : Principal,
) = self {

  // ---------------------------------------------------------------------------
  // Re-exported public types. Defined in types.mo; aliased here so the public
  // candid surface (and any Motoko consumer) is unchanged by the extraction.
  // ---------------------------------------------------------------------------

  public type Token = Types.Token;
  public type DepositError = Types.DepositError;
  public type WithdrawError = Types.WithdrawError;
  public type CanisterConfig = Types.CanisterConfig;
  public type UpsertCanisterError = Types.UpsertCanisterError;
  public type RecordCyclesError = Types.RecordCyclesError;
  public type SuspendCanisterError = Types.SuspendCanisterError;
  public type RemoveCanisterError = Types.RemoveCanisterError;
  public type BatchTrackEntry = Types.BatchTrackEntry;
  public type BatchTrackEntryResult = Types.BatchTrackEntryResult;
  public type BatchTrackError = Types.BatchTrackError;
  public type AddTrackedSnsError = Types.AddTrackedSnsError;
  public type RemoveTrackedSnsError = Types.RemoveTrackedSnsError;
  public type AdminRemoveCanisterError = Types.AdminRemoveCanisterError;
  public type AdminRestoreError = Types.AdminRestoreError;
  public type TrackedCanister = Types.TrackedCanister;
  public type TunableInfo = Types.TunableInfo;
  public type CycleReading = Types.CycleReading;
  public type SwapAttempt = Types.SwapAttempt;
  public type TopUp = Types.TopUp;
  public type CanisterHistory = Types.CanisterHistory;
  public type SnsValidateResult = Types.SnsValidateResult;
  public type SnsWithdrawArg = Types.SnsWithdrawArg;
  public type SnsSetWithdrawDestinationArg = Types.SnsSetWithdrawDestinationArg;
  public type SnsWithdrawDestinationInfo = Types.SnsWithdrawDestinationInfo;
  public type SnsUpsertCanisterArg = Types.SnsUpsertCanisterArg;
  public type SnsSetSuspendedArg = Types.SnsSetSuspendedArg;
  public type SnsRemoveCanisterArg = Types.SnsRemoveCanisterArg;
  public type SnsRecordCyclesArg = Types.SnsRecordCyclesArg;
  public type SnsSetProposalNeuronArg = Types.SnsSetProposalNeuronArg;
  public type SnsGrantAdminArg = Types.SnsGrantAdminArg;
  public type SnsRevokeAdminArg = Types.SnsRevokeAdminArg;
  public type SnsSetupArg = Types.SnsSetupArg;
  public type SnsDeregisterArg = Types.SnsDeregisterArg;
  public type SnsSetDepositConfigArg = Types.SnsSetDepositConfigArg;
  public type SnsSetReportConfigArg = Types.SnsSetReportConfigArg;
  public type SnsSetDrainAlertConfigArg = Types.SnsSetDrainAlertConfigArg;
  public type SnsFunctionRegistration = Types.SnsFunctionRegistration;
  public type SnsDepositAction = Types.SnsDepositAction;
  public type SnsDepositCheckOutcome = Types.SnsDepositCheckOutcome;
  public type SnsReportAction = Types.SnsReportAction;
  public type SnsReportCheckOutcome = Types.SnsReportCheckOutcome;
  public type SnsDrainTrigger = Types.SnsDrainTrigger;
  public type SnsDrainAlertAction = Types.SnsDrainAlertAction;
  public type SnsDrainAlertCheckOutcome = Types.SnsDrainAlertCheckOutcome;
  public type AdminError = Types.AdminError;
  public type AdminSettings = Types.AdminSettings;
  public type AdminTrackedRow = Types.AdminTrackedRow;
  public type AdminTopUpRow = Types.AdminTopUpRow;
  public type AdminSuspendedRow = Types.AdminSuspendedRow;
  public type AdminPageArg = Types.AdminPageArg;
  public type AdminTrackedPage = Types.AdminTrackedPage;
  public type AdminTopUpPage = Types.AdminTopUpPage;
  public type AdminTimerInfo = Types.AdminTimerInfo;
  public type TimerSchedule = Types.TimerSchedule;
  public type AdminMetrics = Types.AdminMetrics;
  public type UpdateAdminSettingsError = Types.UpdateAdminSettingsError;
  public type AdminLpInfo = Types.AdminLpInfo;
  public type AdminServiceFundingInfo = Types.AdminServiceFundingInfo;
  public type AdminLoyaltyInfo = Types.AdminLoyaltyInfo;
  public type MyLoyaltyStatus = Types.MyLoyaltyStatus;
  public type LoyaltyAccount = Types.LoyaltyAccount;
  public type HarvestEvent = Types.HarvestEvent;
  public type LpEvent = Types.LpEvent;
  public type BalanceEventKind = Types.BalanceEventKind;
  public type BalanceEvent = Types.BalanceEvent;
  public type LogLevel = Types.LogLevel;
  public type LogCategory = Types.LogCategory;
  public type LogEntry = Types.LogEntry;
  public type LogFilter = Types.LogFilter;
  public type MetricsSnapshot = Types.MetricsSnapshot;
  public type IcpSwapPoolError = Types.IcpSwapPoolError;
  public type IcpSwapPoolToken = Types.IcpSwapPoolToken;
  public type IcpSwapPoolMetadata = Types.IcpSwapPoolMetadata;

  // ---------------------------------------------------------------------------
  // Blackhole canister reference. The blackhole proxies the management
  // canister's `canister_status` and is the sole controller of every tracked
  // canister (set up by the user during registration). Structural typing only
  // needs the `cycles` field from the success branch.
  // ---------------------------------------------------------------------------

  func blackhole() : actor {
    canisterStatus : (Principal) -> async {
      #ok : { cycles : Nat };
      #err : Text;
    };
    canisterStatuses : ([Principal], Nat) -> async {
      #ok : [{ #ok : { cycles : Nat }; #err : Text }];
      #err : Text;
    };
  } {
    actor (blackholeId.toText());
  };

  // ---------------------------------------------------------------------------
  // SNS root canister reference. An SNS root is a controller of every canister
  // in its DAO and exposes their statuses (incl. cycles) via the open
  // `get_sns_canisters_summary` update — so SNS-controlled canisters need no
  // blackhole controllership. Structural typing pins only `canister_id` and the
  // `cycles` field of each summary's status (Candid width-subtyping drops the
  // rest). Called with `update_canister_list = null`: the `?true` refresh path
  // is governance-only.
  // ---------------------------------------------------------------------------

  type SnsCanisterSummary = { canister_id : ?Principal; status : ?{ cycles : Nat } };

  func snsRoot(root : Principal) : actor {
    get_sns_canisters_summary : ({ update_canister_list : ?Bool }) -> async {
      root : ?SnsCanisterSummary;
      swap : ?SnsCanisterSummary;
      ledger : ?SnsCanisterSummary;
      index : ?SnsCanisterSummary;
      governance : ?SnsCanisterSummary;
      dapps : [SnsCanisterSummary];
      archives : [SnsCanisterSummary];
    };
    list_sns_canisters : ({}) -> async Types.SnsListCanistersResponse;
  } {
    actor (root.toText());
  };

  // Cycles ledger reference — narrow structural type pinned to just `withdraw`.
  // The vendored binding's `Self` is a factory function (the upstream service
  // takes init args), so we declare the live actor type inline.
  transient let cyclesLedger : actor {
    withdraw : shared CyclesLedger.WithdrawArgs -> async {
      #Ok : Nat;
      #Err : CyclesLedger.WithdrawError;
    };
    // US30: re-wrap CMC-minted raw cycles as TCYCLES credited to a participant's
    // deposit subaccount — the same `(with cycles = …) deposit(...)` the icpswap
    // stub uses to pre-fund itself.
    deposit : shared CyclesLedger.DepositArgs -> async CyclesLedger.DepositResult;
  } = actor (Tokens.ledgerCanisterId(#TCYCLES).toText());

  // Cycles Minting Canister reference (US30). Typed to only the two methods the
  // direct-mint path uses: the flat ICP→cycles rate probe and the post-transfer
  // top-up notification. Mainnet id is `rkp4c-7iaaa-aaaaa-aaaca-cai` (passed via
  // the production init arg); local replicas point at the `cmc` stub. Like the
  // blackhole it stays a static `transient let` — it is not made runtime-settable
  // here (deferred, see US30 decision 8). The rate reply's certificate /
  // hash_tree fields are omitted — structural subtyping drops them on decode.
  // Confirm the reply variant tags against the live CMC `.did` before mainnet.
  transient let cmc : actor {
    get_icp_xdr_conversion_rate : () -> async {
      data : { xdr_permyriad_per_icp : Nat64; timestamp_seconds : Nat64 };
    };
    notify_top_up : ({ block_index : Nat64; canister_id : Principal }) -> async {
      #Ok : Nat;                       // cycles minted
      #Err : {
        #Refunded : { block_index : ?Nat64; reason : Text };
        #Processing;
        #TransactionTooOld : Nat64;
        #InvalidTransaction : Text;
        #Other : { error_code : Nat64; error_message : Text };
      };
    };
  } = actor (cmcCanisterId.toText());

  // ---------------------------------------------------------------------------
  // Runtime-tunable constants (MIG-3). Every module-level constant below is
  // `transient`: as plain `let`s in a `persistent actor` they were persisted as
  // stable variables, so on upgrade the stored value was restored and the source
  // initializer SKIPPED — editing a constant did nothing to the live canister.
  // (Same defect as the old stable `snsFunctionSpecs`. The 19 stale stable copies
  // were dropped by a one-shot migration, since removed — see git history.)
  //
  // Operational constants are declared as a `Tunables.Spec` beside the code they
  // govern and read via `tunable(SPEC)`, which prefers a stored override. The
  // override map is Text-keyed on purpose: `var settings : AdminSettings` is an
  // invariant position where a new field traps (M0170) and costs a migration
  // every time, whereas a new key here is data and costs nothing.
  //
  // Protocol constants (LP ticks/fee, the CMC memo) are `transient` but get NO
  // override — a wrong value there breaks top-ups or the LP position outright.
  // ---------------------------------------------------------------------------
  let tunableOverrides : Map.Map<Text, Nat> = Map.empty();

  func tunable(s : Tunables.Spec) : Nat {
    switch (tunableOverrides.get(s.key)) { case (?v) v; case null s.defaultValue };
  };

  // ICPSwap V3 SwapPool reference — narrow structural subset of the upstream
  // candid surface vendored under `src/unicycle_backend/icpswap_pool.did`.
  // Only the five methods the US12 group-swap saga uses are typed here. The
  // `pejtq-…` mainnet pool is the production target; local replicas point at
  // the stub canister in `vendor/icpswap/`.
  // Full-range ticks for the canonical 0.3% fee tier. Confirm against the
  // mainnet pool's `metadata()` once at deploy time and lock as constants.
  // Protocol constants — fixed by the AMM's tick math and the pool's fee tier,
  // so `transient` (corrigible by redeploy) but never runtime-settable.
  transient let LP_FULL_TICK_LOWER : Int = -887220;
  transient let LP_FULL_TICK_UPPER : Int = 887220;
  transient let LP_POOL_FEE : Nat = 3_000;     // 0.3% fee tier — confirm against metadata()
  func icpSwapPool() : actor {
    metadata : shared query () -> async {
      #ok : IcpSwapPoolMetadata;
      #err : IcpSwapPoolError;
    };
    quote : shared query Types.IcpSwapArgs -> async {
      #ok : Nat;
      #err : IcpSwapPoolError;
    };
    depositFrom : shared Types.IcpSwapDepositArgs -> async {
      #ok : Nat;
      #err : IcpSwapPoolError;
    };
    swap : shared Types.IcpSwapArgs -> async {
      #ok : Nat;
      #err : IcpSwapPoolError;
    };
    withdrawToSubaccount : shared Types.IcpSwapWithdrawToSubaccountArgs -> async {
      #ok : Nat;
      #err : IcpSwapPoolError;
    };
    mint : shared Types.IcpSwapMintArgs -> async {
      #ok : Nat;
      #err : IcpSwapPoolError;
    };
    increaseLiquidity : shared Types.IcpSwapIncreaseLiquidityArgs -> async {
      #ok : Nat;
      #err : IcpSwapPoolError;
    };
    claim : shared Types.IcpSwapClaimArgs -> async {
      #ok : { amount0 : Nat; amount1 : Nat };
      #err : IcpSwapPoolError;
    };
    // Live unclaimed fees for a position (token0 = ICP, token1 = TCYCLES). A
    // query, awaited from update contexts the same way `quote` is. Narrow
    // two-field record; Candid subtyping drops any other fields on decode.
    refreshIncome : shared query Nat -> async {
      #ok : { tokensOwed0 : Nat; tokensOwed1 : Nat };
      #err : IcpSwapPoolError;
    };
    // Pause switch. While `available` is false the pool traps every update
    // from a non-whitelisted caller, yet its queries still answer.
    getAvailabilityState : shared query () -> async {
      available : Bool;
      whiteList : [Principal];
    };
  } {
    actor (swapPoolId.toText());
  };

  // NNS SNS-Wasm registry reference (US21). The canonical, NNS-rooted source of
  // truth for deployed SNSes: `list_deployed_snses` returns every instance with
  // both its `governance_canister_id` and `root_canister_id`, the reverse index
  // the backend needs to resolve a governance caller → SNS root. Mainnet id is
  // `qaa6y-5yaaa-aaaaa-aaafa-cai` (passed via the production init arg); local
  // replicas point at the `sns_wasm` stub. Only the two fields read are declared
  // — Candid record subtyping drops the unread ledger/swap/index fields on
  // decode. `list_deployed_snses` is a `query`, awaited from update contexts the
  // same way `icpSwapPool.quote` is.
  transient let snsWasm : actor {
    list_deployed_snses : shared query {} -> async { instances : [Types.DeployedSns] };
  } = actor (snsWasmCanisterId.toText());

  // SNS governance binding (US22). The backend submits proposals on an SNS's
  // behalf by calling that SNS's governance `manage_neuron` with a
  // `MakeProposal`/`Motion` command through a neuron the backend is hotkeyed on.
  // The governance canister varies per SNS (discovered via the US21 registry),
  // so the actor reference is built inline in `submitSnsMotionProposal` (like the
  // per-token `Tokens.ledgerCanisterId(...)` references) — not a module-level binding.
  // These are only the narrow structural types it sends/reads; Candid subtyping
  // drops every other command/field. Verified against a live SNS governance
  // candid (OpenChat `2jvtu-yqaaa-aaaaq-aaama-cai`): request
  // `MakeProposal : Proposal{title;url;summary;action}` with `Motion{motion_text}`;
  // response `command : opt variant { MakeProposal : record { proposal_id : opt
  // record { id : nat64 } }; Error : record { error_message : text } }` (the
  // governance `Error` branch also carries `error_type`, dropped on decode).

  // IC management canister — `canister_info` is callable by any canister and
  // returns the target's controller list. Used by `refreshControllers` so the
  // backend can discover its own controllers without being added as a
  // controller of anything. Called via a 0-delay timer at every install/upgrade.
  // Narrow structural type — `total_num_changes` and `recent_changes` are
  // dropped via Candid subtyping.
  transient let mgmt : actor {
    canister_info : ({
      canister_id : Principal;
      num_requested_changes : ?Nat64;
    }) -> async {
      controllers : [Principal];
      module_hash : ?Blob;
    };
  } = actor ("aaaaa-aa");

  // ---------------------------------------------------------------------------
  // SNS custom-function twins (US20). Each user-facing mutating method gets an
  // SNS-callable pair: an execute twin (`sns*`) and a validate twin
  // (`sns*Validate`). A generic-nervous-system-function proposal carries a
  // single Candid `payload`; governance calls `validator(payload) ->
  // Result<String,String>` to render to voters and `target(payload)` on
  // adoption (a trap = failed proposal). So twins take one record argument and
  // the validator returns the capitalized `variant { Ok; Err }` Rust decodes.
  // The frontend keeps calling the existing methods — these twins exist only
  // for the SNS-proposal path (registration is US23).
  // ---------------------------------------------------------------------------

  // ---------------------------------------------------------------------------
  // Admin model (US29). Effective admin = caller ∈ admins ∪ cachedControllers.
  // `admins` holds principals added explicitly via addAdmin. `cachedControllers`
  // is a snapshot of this canister's own controllers, refreshed automatically
  // by a 0-delay timer at every install/upgrade (see bottom of actor). The
  // deployer is a controller by default, so the bootstrap requires no extra
  // setup — admin powers attach to the deploying identity as soon as the
  // post-install refresh completes (typically within a few seconds).
  // ---------------------------------------------------------------------------

  transient let MAX_TOP_CONTRIBUTORS : Tunables.Spec =
    { key = "maxTopContributors"; defaultValue = 10; min = 1; max = 100 };

  // Cooldown between automatic deposit top-up proposals for one SNS (US24), so
  // the recurring check does not re-file a transfer while the previous one is
  // still in voting. Cleared by `snsSetDepositConfig` so changed settings are
  // acted on immediately.
  //
  // 5.5 days. Was 4 days on the claim that this was "≥ a typical SNS voting
  // period" — it is not: `TransferSnsTreasuryFunds` is a CRITICAL proposal with a
  // longer initial voting period (5 days vs 4), so the cooldown lapsed under a
  // still-open transfer and the next check filed a DUPLICATE proposal. 5.5 days
  // clears an uncontested critical proposal. It does NOT cover the tail case:
  // wait-for-quiet extends the deadline on late vote swings, so a contested
  // transfer can outlive this and still draw a duplicate. Closing that needs a
  // governance `get_proposal` check on the submitted id, not a longer constant.
  transient let DEPOSIT_PROPOSAL_COOLDOWN_NS : Tunables.Spec =
    { key = "depositProposalCooldownNs"; defaultValue = 11 * Durations.DAY_NS / 2; min = Durations.DAY_NS; max = 30 * Durations.DAY_NS };

  var settings : AdminSettings = {
    cycleCheckIntervalSeconds = 14_400; // 4 hours
    maxReadingsPerCanister = 900;
    maxTopUpsPerCanister = 900;
    batchSize = 100;
    baseServiceFeeBps = 1_000;
    lpDrainThresholdTcycles = 1_000_000_000_000;
    serviceFundingThresholdTcycles = 10_000_000_000_000;
    maxOwners = 10_000;
    maxCanistersPerOwner = 200;
    swapSlippageBps = 300; // 3% floor on internal LP/harvest swaps (FIN-1)
    harvestThresholdTcycles = 100_000_000_000; // 0.1 T — min pending reward worth harvesting
  };

  let admins : Set.Set<Principal> = Set.empty();
  var cachedControllers : [Principal] = [];

  // Re-pointable ICPSwap pool (US29). Seeded from the icpSwapPoolId init arg;
  // changed at runtime via setIcpSwapPool so re-pointing at a new pool needs no
  // redeploy. Persisted — survives upgrades; --mode reinstall resets to the arg.
  var swapPoolId : Principal = icpSwapPoolId;

  // Re-pointable blackhole canister. Seeded from the blackholeCanisterId init
  // arg; changed at runtime via setBlackholeCanister so swapping the blackhole
  // (e.g. on mainnet) needs no redeploy. Persisted — survives upgrades;
  // --mode reinstall resets to the arg.
  var blackholeId : Principal = blackholeCanisterId;

  // SNS governance → root resolution cache (US21). Rebuilt from the NNS
  // SNS-Wasm registry by `refreshSnsRegistry` — a 0-delay startup timer (see
  // bottom of actor) and live on a cache miss in `resolveSnsRoot`. Persisted
  // but cheap to lose: fully reconstructable from the registry.
  var snsRootByGovernance : Map.Map<Principal, Principal> = Map.empty();

  // SNS proposal-submission neuron (US22), root-keyed: the neuron the SNS has
  // hotkeyed to the backend and recorded via `snsSetProposalNeuron`, used by
  // `submitSnsMotionProposal` to call that SNS's governance `manage_neuron`.
  // Persisted like `tracked` — cheap to lose, and the SNS re-records it via the
  // same twin (a `--mode reinstall` wipes it anyway).
  let snsProposalNeuron : Map.Map<Principal, Blob> = Map.empty();

  // SNS admins (US27): root → principals the SNS has authorized to act on its
  // behalf from the frontend. Additive grant (snsGrantAdmin); US28 revokes.
  // Persisted like `tracked` — cheap to lose (`--mode reinstall` wipes it).
  let snsAdmins : Map.Map<Principal, Set.Set<Principal>> = Map.empty();

  // Automatic deposit top-up config + resubmit guard (US24), both root-keyed.
  // `snsDepositConfig` holds the SNS's min/amount/report settings; an absent
  // entry (or `minBalanceE8s == 0`) means no auto-deposit. `snsLastDepositProposal`
  // records the ns timestamp of the last submitted transfer per root so the recurring
  // check honours `DEPOSIT_PROPOSAL_COOLDOWN_NS`. Persisted but cheap to lose —
  // the SNS re-sets config by proposal and the cooldown simply restarts.
  let snsDepositConfig : Map.Map<Principal, SnsSetDepositConfigArg> = Map.empty();

  // Per-SNS destination for non-ICP (ICRC) token withdrawals, keyed to the SNS
  // root. Absent → the governance default account is used (see SnsWithdraw).
  let snsWithdrawDestination : Map.Map<Principal, Types.SnsWithdrawDestinationAccount> = Map.empty();
  let snsLastDepositProposal : Map.Map<Principal, Nat> = Map.empty();

  // Recurring cycle-usage report config + cadence guard (US25), both root-keyed.
  // `snsReportConfig` holds the SNS's cadence (`cadenceDays == 0` disables);
  // `snsLastReportProposal` records the ns timestamp of the last submitted report
  // so the recurring check fires only when `now − last ≥ cadenceDays · DAY_NS`. The
  // cadence itself is the guard — no separate cooldown. Persisted but cheap to
  // lose: the SNS re-sets config by proposal and the cadence simply restarts.
  let snsReportConfig : Map.Map<Principal, SnsSetReportConfigArg> = Map.empty();
  let snsLastReportProposal : Map.Map<Principal, Nat> = Map.empty();

  // Cycle-drain alert config + cooldown guard (US26), both root-keyed.
  // `snsDrainAlertConfig` holds the SNS's per-window % thresholds (all `== 0`
  // disables); `snsLastDrainAlertProposal` records the ns timestamp of the last
  // submitted alert so the recurring check honours `alertCooldownDays · DAY_NS` (the
  // configurable max frequency). `snsSetDrainAlertConfig` clears the timestamp so
  // a new config can alert on the next check. Persisted but cheap to lose.
  let snsDrainAlertConfig : Map.Map<Principal, SnsSetDrainAlertConfigArg> = Map.empty();
  let snsLastDrainAlertProposal : Map.Map<Principal, Nat> = Map.empty();   // root → ns timestamp of last alert

  // User-tracked SNSes (middle-ground funding): user principal → set of SNS
  // roots the user has chosen to help fund from their OWN deposit subaccount.
  // The canisters themselves live in `tracked[user]` stamped with
  // `config.snsRoot` — this map only drives the nav, the upsert verification
  // fallback, and the cascade on removeTrackedSns. Persisted like `tracked`.
  let userTrackedSnsRoots : Map.Map<Principal, Set.Set<Principal>> = Map.empty();

  // Hard per-user cap on tracked SNSes: bounds the number of outbound
  // list_sns_canisters calls one upsert fallback can trigger.
  transient let MAX_TRACKED_SNS_PER_USER : Tunables.Spec =
    { key = "maxTrackedSnsPerUser"; defaultValue = 16; min = 1; max = 1_000 };

  // Tracked-canister registry: per-caller map of canister id → config. Persists
  // across upgrades via the persistent actor default.
  let tracked : Map.Map<Principal, Map.Map<Principal, CanisterConfig>> = Map.empty();

  // Cycle readings keyed by canister id only — history is a property of the
  // canister, not of the principal tracking it. Multiple owners tracking the
  // same canister share one newest-first list capped at
  // settings.maxReadingsPerCanister. Read access is still gated by `tracked` so
  // non-trackers cannot peek. Cross-owner cleanup on removal lives in
  // `removeTrackedEntry` — the row is dropped iff no owner still tracks it.
  let cycleHistory : Map.Map<Principal, [CycleReading]> = Map.empty();

  // Which source last produced a successful reading for a canister. Keyed by
  // canister id only, exactly like `cycleHistory` — the read source is a
  // property of the canister, not of the principal tracking it. Cheap to lose:
  // an absent entry falls back to ReadRoute.primaryFor's structural rule (which
  // reproduces the pre-`readSource` routing) and the next successful read
  // re-seeds it. A brand-new top-level stable variable, so no migration —
  // MIG-2 governs shape changes to records already inside a Map, and this map
  // is new rather than changed. Dropped in `removeTrackedEntry` when the last
  // owner stops tracking the canister.
  let readSource : Map.Map<Principal, Types.ReadSource> = Map.empty();

  // Per-caller top-up attempts: owner → canister → newest-first capped at
  // settings.maxTopUpsPerCanister. Top-ups are keyed by owner because each one
  // burns that owner's deposited tcycles — unlike readings, which describe
  // the canister itself. Per-owner cleanup on removal lives in
  // `removeTrackedEntry`.
  let topUpHistory : Map.Map<Principal, Map.Map<Principal, [TopUp]>> = Map.empty();

  // Consecutive unsuccessful servicing attempts: owner → canister → count.
  // Its own top-level map rather than a field on CanisterConfig, which lives
  // inside `tracked` — an invariant position where even an additive `?Nat`
  // traps at install (M0170). New top-level state needs no migration, the same
  // reasoning `readSource` above was declared under. Cleanup on removal lives
  // in `removeTrackedEntry`, alongside `topUpHistory`'s.
  let failureStreak : Map.Map<Principal, Map.Map<Principal, Nat>> = Map.empty();

  // (owner, canisterId) pairs with a withdraw in flight. Transient — resets
  // to empty on upgrade; acceptable because any in-flight `await` is dropped
  // on upgrade anyway. Nested Map<Principal, Set<Principal>> avoids the need
  // for a tuple-keyed compare function.
  transient let topUpsInFlight : Map.Map<Principal, Set.Set<Principal>> = Map.empty();

  // Recent manual "Record now" checks per account (caller, or SNS root) for the
  // todo-24 rate cap. Transient — resets on upgrade (controller-only); the
  // motoko skill recommends transient for rate limiters. See `lib/RateLimit`.
  transient let manualChecks : Map.Map<Principal, [RateLimit.Check]> = Map.empty();

  // Global token-bucket rate limit (DOS-2). The per-account `manualChecks` cap
  // is trivially bypassed by rotating principals; this bounds the AGGREGATE rate
  // of ingress calls that force backend-paid outbound calls (upsertCanister's
  // controllership probe; recordCyclesNow's status read + top-up). Sized for
  // ~60 calls/min sustained with a ~2-minute burst — far above any legitimate
  // single user, far below a drain. Transient: a cold/just-upgraded canister
  // starts with a full bucket. See `lib/TokenBucket`.
  transient let GLOBAL_BUCKET_CAPACITY : Tunables.Spec =
    { key = "globalBucketCapacity"; defaultValue = 120; min = 10; max = 10_000 };
  transient let GLOBAL_BUCKET_REFILL_INTERVAL_NS : Tunables.Spec =
    { key = "globalBucketRefillIntervalNs"; defaultValue = 1_000_000_000; min = 100_000_000; max = 60_000_000_000 }; // 1 token/sec → ~60/min
  transient var globalBucket : TokenBucket.Bucket = TokenBucket.init(tunable(GLOBAL_BUCKET_CAPACITY));

  // Flat cost of one batch tracking call, regardless of entry count. The bucket
  // above bounds backend-paid OUTBOUND calls, and a batch makes at most two in
  // the common path — one SNS canisters summary plus one batched blackhole read
  // — however many canisters it carries. The plain-user fallback can add one
  // list_sns_canisters per tracked root, but that is bounded per USER
  // (maxTrackedSnsPerUser), not per entry. A single upsertCanister can already
  // trigger up to 17 outbound calls for one token, so per token a batch is
  // strictly less amplifying than the calls it replaces.
  transient let BATCH_TOKEN_COST : Nat = 4;

  // Throttle the live SNS-Wasm registry refresh triggered on a `resolveSnsRoot`
  // cache miss (DOS-3/AUTH-6): repeated misses from unrecognized/rotating
  // callers must not each force a paid `list_deployed_snses`. A genuinely new
  // SNS resolves on the next call after the window. Transient — a fresh 0 just
  // permits the first refresh.
  transient let SNS_REFRESH_MIN_INTERVAL_NS : Tunables.Spec =
    { key = "snsRefreshMinIntervalNs"; defaultValue = 60_000_000_000; min = 1_000_000_000; max = 3_600_000_000_000 }; // 60s
  transient var lastSnsRefreshNs : Nat = 0;

  // Single-saga in-flight flag for the US12 group-swap path. Concurrent
  // firings during a running saga return silently; the next trigger
  // re-aggregates. Transient — resets to false on upgrade (any in-flight
  // saga's awaits are dropped anyway).
  transient var groupSwapInFlight : Bool = false;

  // Live ledger fees, lifted to constants so the saga's per-participant
  // deficit / staging math doesn't pay a round-trip per quote loop. If either
  // ledger changes its `icrc1_fee`, set the override — a source bump alone did
  // NOT reach the deployed canister while these were persisted stable `let`s,
  // which is exactly what this comment used to promise. `min = 0` is deliberate:
  // a zero-fee ledger is legal.
  transient let ICP_LEDGER_FEE : Tunables.Spec =
    { key = "icpLedgerFee"; defaultValue = 10_000; min = 0; max = 1_000_000 };
  transient let TCYCLES_LEDGER_FEE : Tunables.Spec =
    { key = "tcyclesLedgerFee"; defaultValue = 100_000_000; min = 0; max = 10_000_000_000 };

  // Accessors rather than `tunable(SPEC)` at each site: these two are read from
  // ~60 places across the swap/saga math, and `name()` keeps that code legible.
  func icpLedgerFee() : Nat = tunable(ICP_LEDGER_FEE);
  func tcyclesLedgerFee() : Nat = tunable(TCYCLES_LEDGER_FEE);

  // "TPUP" — MEMO_TOP_UP_CANISTER; the NNS CMC only mints for an ICP transfer
  // carrying this memo (US30). The canonical NNS constant is the u64 0x50555054.
  // We transfer via `icrc1_transfer`, so the memo travels as the ICRC-1 blob
  // (`icrc1_memo`). The live CMC decodes that blob with `u64::from_le_bytes` and
  // requires EXACTLY 8 bytes — any other length is read as Memo(0) and rejected.
  // So the bytes below are 0x50555054 little-endian, zero-padded to 8 bytes.
  // (The local `cmc` stub ignores the memo, so a wrong value still passes local
  // verification — this encoding was confirmed against the mainnet CMC source.)
  // Protocol constant — the CMC mints only for this exact memo. Never settable.
  transient let MEMO_TOP_UP_CANISTER : Blob = Blob.fromArray([0x54 : Nat8, 0x50, 0x55, 0x50, 0x00, 0x00, 0x00, 0x00]);

  // Lifetime of the swap saga's ICP approve to the pool. The pool pulls within
  // seconds; an expired allowance reads as 0, which only blocks a refund.
  transient let DEPOSIT_APPROVE_TTL_NS : Nat = 5 * 60 * 1_000_000_000;

  // 10% over-purchase applied to the aggregated swap *target* (the ratio lives
  // in `SwapMath.OVER_PURCHASE_NUM`/`_DEN`), which sizes `quotedInput` /
  // `totalIcpIn` in `runGroupSwap`. The matching swap floor (`amountOutMinimum`
  // in step 4) is the bare `survivingDemand + n · tcyclesLedgerFee()` — the 10%
  // gap is the slippage cushion. On a slip-free swap the excess TCYCLES land in
  // each user's deposit subaccount and are consumed by the next trigger's
  // pass-1 direct withdraw, paying for that retry's cycles-ledger fee.

  // ---------------------------------------------------------------------------
  // LP routing state (US16). Per-top-up service fees pool in the backend's own
  // default TCYCLES account; an LP-routing saga drains the pool into a single
  // Unicycle-owned ICPSwap position once it crosses `lpDrainThresholdTcycles`.
  // ---------------------------------------------------------------------------

  // Persistent: id of the Unicycle-owned LP position on the configured pool.
  // `null` until the first drain mints; thereafter survives upgrades.
  var lpPositionId : ?Nat = null;
  // Cumulative tcycles fees ever transferred into the fee pool. Stable; never
  // decremented (drains move the live balance, not this counter). Used by admin
  // LP info + US18's eventual proportional-rebate math.
  var cumulativeFeesTcycles : Nat = 0;
  // Cumulative tcycles ever funded into the LP directly by admins (not fees).
  // Stable audit counter; never decremented. Deliberately separate from
  // `cumulativeFeesTcycles` so admin funding grows the position without ever
  // touching the loyalty shares denominator (reward share unaffected).
  var cumulativeAdminFundedTcycles : Nat = 0;

  // Harvested ICP sitting in the backend's default ICP account, awaiting the
  // next LP drain. A COUNTER, never a balance read: the default ICP account
  // also stages user funds mid-group-swap (prepareAndDepositIcp), so a
  // balance read cannot distinguish provenance. Incremented by the net
  // claimed ICP leg on harvest (the pool auto-withdraws it here);
  // decremented when the drain deposits it into the pool. Must never
  // overstate the live balance (understatement is safe): failed drain legs
  // shave the fees they may have consumed. Stable.
  var pendingHarvestIcp : Nat = 0;

  // ---------------------------------------------------------------------------
  // Service-funding routing state (US17). When the primary admin's TCYCLES
  // deposit subaccount is below `serviceFundingThresholdTcycles`, per-top-up
  // fees are redirected there (to fund the service canisters via the normal
  // top-up engine) instead of to the fee pool (US16 → LP).
  // ---------------------------------------------------------------------------

  // The one admin whose deposit subaccount funds the service canisters and
  // receives redirected fees. `null` until designated; while null, redirection
  // is off and all fees follow US16 (→ fee pool). Stable across upgrades.
  var primaryAdmin : ?Principal = null;

  // Cumulative TCYCLES fees ever redirected to the primary admin's subaccount
  // (the service-funding portion of total fees). Stable; never decremented.
  var cumulativeServiceFundingTcycles : Nat = 0;

  // ---------------------------------------------------------------------------
  // Loyalty rebate state (US18). Surplus LP rewards (trading fees the
  // Unicycle-owned position earns, net of the service-funding slice) are shared
  // to users on an accumulated-reward-per-share basis: a global accumulator
  // advances on each harvest by `surplus / totalShares`, where a user's shares
  // are the net fees they have historically paid. A rebate is pure internal
  // accounting — the user's accrued credit offsets the fee they owe and the
  // tokens never leave the LP. `cumulativeFeesTcycles` (US16) doubles as the
  // live total-shares denominator (both move by `net` on every charge).
  // ---------------------------------------------------------------------------

  // Per-user loyalty accounting. Empty until the first fee. Stable.
  let loyalty : Map.Map<Principal, LoyaltyAccount> = Map.empty();

  // Reward-per-share accumulator (scaled by Loyalty.ACC_PRECISION). Advances on
  // each harvest via Loyalty.advance(_, surplus, cumulativeFeesTcycles). Stable.
  var accRewardPerShare : Nat = 0;

  // Audit counters (stable; never decremented):
  var cumulativeSurplusRewardsTcycles : Nat = 0; // surplus shared to users over all harvests
  var cumulativeRebatesGrantedTcycles : Nat = 0; // rebate credit ever claimed

  transient let MAX_HARVEST_EVENTS : Tunables.Spec =
    { key = "maxHarvestEvents"; defaultValue = 30; min = 5; max = 10_000 };
  var harvestHistory : [HarvestEvent] = [];
  transient var harvestInFlight : Bool = false;

  // Minimum tracked harvest ICP (e8s) worth depositing into the pool — below
  // this the ICP leg is skipped and the counter accumulates (a deposit costs
  // 2 x icpLedgerFee(); don't spend fees on dust).
  transient let LP_MIN_ICP_DEPOSIT : Tunables.Spec =
    { key = "lpMinIcpDeposit"; defaultValue = 1_000_000; min = 10_000; max = 10_000_000_000 }; // 0.01 ICP

  // Newest-first capped audit log of drain attempts (success + failure).
  transient let MAX_LP_EVENTS : Tunables.Spec =
    { key = "maxLpEvents"; defaultValue = 30; min = 5; max = 10_000 };
  var lpHistory : [LpEvent] = [];

  // Saga-level guard. Concurrent firings during a running drain return silently;
  // the next firing re-checks the threshold. Transient — any in-flight async hop
  // is dropped on upgrade.
  transient var lpDrainInFlight : Bool = false;

  // Prevents the recurring sweep from overlapping itself (ASYNC-1). The timer is
  // a recurringTimer, so it fires every interval regardless of whether the prior
  // firing finished; without this, a sweep that outruns the interval (or a tight
  // `cycleCheckIntervalSeconds`) re-enters while suspended and doubles the
  // blackhole reads. Transient; `performCycleCheck` clears it in a `finally`,
  // so a throw or trap mid-sweep can't leave it set.
  transient var cycleCheckInFlight : Bool = false;

  // Per-root guard for the proposal-submitting SNS checks (ASYNC-1). Each
  // checkSns* core reads its cooldown, awaits, then stamps the cooldown only
  // AFTER submitting — a TOCTOU where two concurrent runs for the same root (a
  // timer overlap, or the timer racing an adminSnsRun*Check) both pass the
  // cooldown and submit DUPLICATE treasury/motion proposals. Claimed
  // synchronously right before each submit await and released on both outcomes,
  // so only one run per root can submit. Shared across the three check types:
  // they run sequentially within a sweep, so this only blocks a concurrent
  // (admin-vs-timer) check of the same root, deferring it one cycle.
  transient let snsCheckInFlight : Set.Set<Principal> = Set.empty<Principal>();

  // ---------------------------------------------------------------------------
  // History recording: per-owner balance events, operational/audit log, and
  // service-metrics snapshots. All newest-first, capped via
  // History.prependCapped — same shape as lpHistory/harvestHistory. Caps are
  // constants (not AdminSettings) following the MAX_LP_EVENTS precedent.
  // ---------------------------------------------------------------------------

  transient let MAX_BALANCE_EVENTS_PER_OWNER : Tunables.Spec =
    { key = "maxBalanceEventsPerOwner"; defaultValue = 500; min = 10; max = 10_000 };
  transient let MAX_LOG_ENTRIES : Tunables.Spec =
    { key = "maxLogEntries"; defaultValue = 1_000; min = 100; max = 100_000 };
  transient let MAX_METRICS_SNAPSHOTS : Tunables.Spec =
    { key = "maxMetricsSnapshots"; defaultValue = 4_096; min = 100; max = 100_000 }; // > 1 year of snapshots at the default check interval

  // Extra balance re-reads `awaitTcyclesSettled` will spend waiting for a saga
  // delivery to clear the pool's withdraw queue. Each is a ledger round-trip,
  // so this is a few seconds of slack per participant, and the retry loop's own
  // work between participants adds more. Exhausting it is not an error — the
  // top-up records as `#deferred` and the next sweep finishes it.
  transient let SETTLE_POLL_ATTEMPTS : Tunables.Spec =
    { key = "settlePollAttempts"; defaultValue = 5; min = 1; max = 50 };

  // Consecutive failed servicing attempts before a tracked canister is
  // auto-suspended. At the 4-hour default sweep interval, 5 is ~20 hours of
  // uninterrupted failure. `min = 0` is the kill switch: 0 disables
  // auto-suspension entirely without a redeploy.
  transient let MAX_CONSECUTIVE_TOPUP_FAILURES : Tunables.Spec =
    { key = "maxConsecutiveTopUpFailures"; defaultValue = 5; min = 0; max = 100 };

  // Every runtime-settable tunable, for `adminListTunables` / `adminSetTunable`.
  // `transient` like `snsFunctionSpecs`: a compile-time registry that must
  // re-evaluate from source on every upgrade. Declared here because it forward-
  // references nothing — all specs above are already in scope. Adding an entry
  // needs no migration; the override map is keyed by `key : Text`.
  transient let TUNABLE_SPECS : [Tunables.Spec] = [
    MAX_TOP_CONTRIBUTORS,
    DEPOSIT_PROPOSAL_COOLDOWN_NS,
    MAX_TRACKED_SNS_PER_USER,
    GLOBAL_BUCKET_CAPACITY,
    GLOBAL_BUCKET_REFILL_INTERVAL_NS,
    SNS_REFRESH_MIN_INTERVAL_NS,
    ICP_LEDGER_FEE,
    TCYCLES_LEDGER_FEE,
    MAX_HARVEST_EVENTS,
    LP_MIN_ICP_DEPOSIT,
    MAX_LP_EVENTS,
    MAX_BALANCE_EVENTS_PER_OWNER,
    MAX_LOG_ENTRIES,
    MAX_METRICS_SNAPSHOTS,
    SETTLE_POLL_ATTEMPTS,
    MAX_CONSECUTIVE_TOPUP_FAILURES,
  ];

  // owner → newest-first balance events (owner = person or SNS root).
  let balanceEvents : Map.Map<Principal, [BalanceEvent]> = Map.empty();
  var logEntries : [LogEntry] = [];
  var logSeq : Nat = 0;
  var metricsSnapshots : [MetricsSnapshot] = [];

  // Audit counters (stable; never decremented):
  var cumulativeTopUpsSucceeded : Nat = 0;
  var cumulativeTopUpsFailed : Nat = 0;
  var cumulativeTopUpTcycles : Nat = 0; // successful top-up volume
  var lastCycleCheckAt : ?Nat = null; // ns of the last completed sweep

  func recordBalanceEvent(
    owner : Principal,
    token : Token,
    amount : Nat,
    direction : { #credit; #debit },
    kind : Types.BalanceEventKind,
  ) {
    let prior = switch (balanceEvents.get(owner)) {
      case (?arr) arr;
      case null { [] };
    };
    let event : BalanceEvent = { at = Int.abs(Time.now()); token; amount; direction; kind };
    balanceEvents.add(owner, History.prependCapped(prior, event, tunable(MAX_BALANCE_EVENTS_PER_OWNER)));
  };

  func log(level : Types.LogLevel, category : Types.LogCategory, message : Text, caller : ?Principal) {
    logSeq += 1;
    let entry : LogEntry = { seq = logSeq; at = Int.abs(Time.now()); level; category; message; caller };
    logEntries := History.prependCapped(logEntries, entry, tunable(MAX_LOG_ENTRIES));
  };

  func recordReading(
    canisterId : Principal,
    result : { #ok : Nat; #err : Text },
  ) {
    let reading : CycleReading = { recordedAt = Int.abs(Time.now()); result };
    cycleHistory.add(canisterId, History.prependCapped(readingsFor(canisterId), reading, settings.maxReadingsPerCanister));
  };

  func readingsFor(canisterId : Principal) : [CycleReading] {
    switch (cycleHistory.get(canisterId)) {
      case null { [] };
      case (?arr) { arr };
    };
  };

  func recordTopUp(
    owner : Principal,
    canisterId : Principal,
    amount : Nat,
    result : { #ok : Nat; #err : Text; #deferred : Text },
    swap : ?SwapAttempt,
    serviceFee : Nat,
    feeError : ?Text,
    rebateApplied : Nat,
  ) {
    let entry : TopUp = {
      attemptedAt = Int.abs(Time.now());
      amount;
      result;
      swap;
      serviceFee;
      feeError;
      rebateApplied;
    };
    let userMap = switch (topUpHistory.get(owner)) {
      case (?m) m;
      case null {
        let fresh = Map.empty<Principal, [TopUp]>();
        topUpHistory.add(owner, fresh);
        fresh;
      };
    };
    let prior = switch (userMap.get(canisterId)) {
      case (?arr) arr;
      case null { [] };
    };
    userMap.add(canisterId, History.prependCapped(prior, entry, settings.maxTopUpsPerCanister));

    // Counters + operational log + balance events. This is the single choke
    // point both passes record through, so every top-up attempt lands here.
    switch (result) {
      case (#ok _) {
        cumulativeTopUpsSucceeded += 1;
        cumulativeTopUpTcycles += amount;
        log(#info, #topUp, "top-up " # canisterId.toText() # " +" # amount.toText() # " cycles for " # owner.toText(), null);
        // Record the post-top-up balance as a fresh reading so the canister's
        // cycle-balance jump shows in the UI immediately, without waiting for
        // the next sweep (todo-17). Anchored on the reading taken moments ago in
        // this same firing; skipped if somehow no #ok reading exists.
        switch (History.postTopUpBalance(readingsFor(canisterId), amount)) {
          case (?bal) { recordReading(canisterId, #ok bal) };
          case null {};
        };
        recordBalanceEvent(owner, #TCYCLES, amount + tcyclesLedgerFee(), #debit, #topUp { canisterId });
        // Fee charge moved tokens only when no transfer error and a net fee was
        // due; a fully-rebated charge moves nothing but still records the
        // rebate usage (amount 0, rebateApplied > 0).
        if (feeError == null and (serviceFee > 0 or rebateApplied > 0)) {
          let feeDelta = if (serviceFee > 0) serviceFee + tcyclesLedgerFee() else 0;
          recordBalanceEvent(owner, #TCYCLES, feeDelta, #debit, #feeCharge { canisterId; rebateApplied });
        };
      };
      case (#err msg) {
        cumulativeTopUpsFailed += 1;
        log(#error, #topUp, "top-up " # canisterId.toText() # " failed for " # owner.toText() # ": " # msg, null);
      };
      // Funding landed but the tokens were still in the pool's withdraw queue —
      // no withdraw was attempted, so this counts as neither success nor
      // failure. The next sweep tops up from the settled balance.
      case (#deferred msg) {
        log(#warn, #topUp, "top-up " # canisterId.toText() # " deferred for " # owner.toText() # ": " # msg, null);
      };
    };
    // Every top-up attempt in the service lands here — both passes, sweep and
    // manual alike — so this is the one place the top-up half of the streak
    // needs to be scored. Placed after the block above so the auto-suspend
    // warning reads AFTER the failure line that caused it.
    applyStreakVerdict(owner, canisterId, FailureStreak.topUpVerdict(result));
    switch (feeError) {
      case (?msg) { log(#error, #fee, "fee transfer failed for " # owner.toText() # " (" # canisterId.toText() # "): " # msg, null) };
      case null {};
    };
    // Swap/mint funding legs: ICP debited from the owner's subaccount (fee
    // overhead differs per source — see prepareAndDepositIcp / mintForParticipant)
    // and TCYCLES delivered into it. A swap-source `#err` outcome means the
    // ICP was recovered back to the subaccount (only fees leaked) — no debit
    // event; a mint-source `#err` with a contribution means the ICP is parked
    // at the CMC, so the subaccount debit is real. (Exception: a deposit leg
    // whose staged ICP could not be refunded books no debit either; its `#err`
    // text names the amount and where it sits.)
    switch (swap) {
      case (?s) {
        let consumed = switch (s.source, s.outcome) {
          case (#swap, #err _) { false };
          case (_, _) { s.amountIn > 0 };
        };
        if (consumed) {
          let feeOverhead = switch (s.source) {
            case (#swap) { 3 * icpLedgerFee() };
            case (#mint) { icpLedgerFee() };
          };
          let fundingKind : Types.BalanceEventKind = switch (s.source) {
            case (#swap) { #swapFunding { canisterId } };
            case (#mint) { #mintFunding { canisterId } };
          };
          recordBalanceEvent(owner, #ICP, s.amountIn + feeOverhead, #debit, fundingKind);
        };
        if (s.amountOut > 0) {
          let deliveryKind : Types.BalanceEventKind = switch (s.source) {
            case (#swap) { #swapDelivery { canisterId } };
            case (#mint) { #mintDelivery { canisterId } };
          };
          recordBalanceEvent(owner, #TCYCLES, s.amountOut, #credit, deliveryKind);
        };
      };
      case null {};
    };
  };

  func topUpsFor(owner : Principal, canisterId : Principal) : [TopUp] {
    switch (topUpHistory.get(owner)) {
      case null { [] };
      case (?userMap) {
        switch (userMap.get(canisterId)) {
          case null { [] };
          case (?arr) { arr };
        };
      };
    };
  };

  func streakFor(owner : Principal, canisterId : Principal) : Nat {
    switch (failureStreak.get(owner)) {
      case null { 0 };
      case (?userMap) {
        switch (userMap.get(canisterId)) { case null { 0 }; case (?n) { n } };
      };
    };
  };

  func clearStreak(owner : Principal, canisterId : Principal) {
    switch (failureStreak.get(owner)) {
      case null {};
      case (?userMap) { ignore userMap.delete(canisterId) };
    };
  };

  // Applies ONE servicing verdict for a pair and auto-suspends the entry when
  // the streak reaches the threshold. The only writer of `failureStreak`
  // besides `clearStreak`.
  //
  // Callers must not invoke this while iterating `tracked` — it can call
  // `setCanisterSuspendedFor`, which writes into that map. `runCycleSweep`
  // therefore stages its verdicts and applies them after its snapshot loop.
  func applyStreakVerdict(owner : Principal, canisterId : Principal, v : FailureStreak.Verdict) {
    if (v == #neutral) return;
    // `recordTopUp` can land after a mid-saga removal; refusing here stops it
    // resurrecting a streak row for a no-longer-tracked pair, the same guard
    // `setCanisterSuspendedFor` applies for its own write.
    if (configFor(owner, canisterId) == null) return;
    let next = FailureStreak.apply(streakFor(owner, canisterId), v);
    if (next == 0) { clearStreak(owner, canisterId); return };
    let userMap = switch (failureStreak.get(owner)) {
      case (?m) m;
      case null {
        let fresh = Map.empty<Principal, Nat>();
        failureStreak.add(owner, fresh);
        fresh;
      };
    };
    userMap.add(canisterId, next);
    if (FailureStreak.trips(next, tunable(MAX_CONSECUTIVE_TOPUP_FAILURES))) {
      // Reuses the ordinary suspension: same 60-day deadline, same expiry
      // auto-removal. The `configFor` guard above already covers the only way
      // this can fail, so the result is discarded.
      ignore setCanisterSuspendedFor(owner, canisterId, true);
      log(
        #warn,
        #topUp,
        "auto-suspended " # canisterId.toText() # " for " # owner.toText()
        # " after " # next.toText() # " consecutive failures",
        null,
      );
    };
  };

  // Drops a (owner, canisterId) from the per-owner tracking + top-up history,
  // and drops the shared `cycleHistory[canisterId]` row iff no other owner
  // still tracks the canister. Called by the inline suspend-expiry branch in
  // the cycle-check sweeps and by the explicit `removeCanister` update — both
  // manual and timer-driven removal converge on this one helper.
  func removeTrackedEntry(owner : Principal, canisterId : Principal) {
    switch (tracked.get(owner)) {
      case null {};
      case (?userMap) { ignore userMap.delete(canisterId) };
    };
    switch (topUpHistory.get(owner)) {
      case null {};
      case (?userMap) { ignore userMap.delete(canisterId) };
    };
    clearStreak(owner, canisterId);
    // Scan the live `tracked` post-mutation: the just-removed owner is
    // correctly excluded. If no other owner still tracks the canister, drop
    // the shared readings — otherwise leave them for the remaining trackers.
    var stillTracked = false;
    label scan for ((_otherOwner, otherMap) in tracked.entries()) {
      switch (otherMap.get(canisterId)) {
        case (?_) { stillTracked := true; break scan };
        case null {};
      };
    };
    if (not stillTracked) {
      ignore cycleHistory.delete(canisterId);
      // Same lifetime as the shared readings: the remembered source describes
      // the canister, so it goes when the last owner stops tracking it.
      ignore readSource.delete(canisterId);
    };
  };

  func inFlightContains(owner : Principal, canisterId : Principal) : Bool {
    switch (topUpsInFlight.get(owner)) {
      case null { false };
      case (?set) { set.contains(canisterId) };
    };
  };

  func inFlightAdd(owner : Principal, canisterId : Principal) {
    let set = switch (topUpsInFlight.get(owner)) {
      case (?s) s;
      case null {
        let fresh = Set.empty<Principal>();
        topUpsInFlight.add(owner, fresh);
        fresh;
      };
    };
    set.add(canisterId);
  };

  func inFlightRemove(owner : Principal, canisterId : Principal) {
    switch (topUpsInFlight.get(owner)) {
      case null {};
      case (?set) { ignore set.delete(canisterId) };
    };
  };

  // The locks one `runTopUps` run holds: the pairs whose `topUpsInFlight` flag
  // it set (keyed "owner/canister") and whether it holds `groupSwapInFlight`.
  // Flags taken and dropped through these helpers keep the record exact, so
  // `runTopUps` releases only what an aborted run still holds — never a flag
  // another run has taken since.
  type FiringLocks = { pairs : Map.Map<Text, (Principal, Principal)>; var saga : Bool };

  func inFlightTake(locks : FiringLocks, owner : Principal, canisterId : Principal) {
    inFlightAdd(owner, canisterId);
    locks.pairs.add(owner.toText() # "/" # canisterId.toText(), (owner, canisterId));
  };

  func inFlightRelease(locks : FiringLocks, owner : Principal, canisterId : Principal) {
    inFlightRemove(owner, canisterId);
    ignore locks.pairs.delete(owner.toText() # "/" # canisterId.toText());
  };

  // SNS admin nested-set helpers (US27), copying the inFlight* idiom. Whether a
  // caller may act for a root, and the additive grant `snsGrantAdmin` drives.
  func isSnsAdmin(caller : Principal, root : Principal) : Bool {
    if (caller.isAnonymous()) return false;
    switch (snsAdmins.get(root)) {
      case null { false };
      case (?set) { set.contains(caller) };
    };
  };

  func snsAddAdmin(root : Principal, admin : Principal) {
    let set = switch (snsAdmins.get(root)) {
      case (?s) s;
      case null { let fresh = Set.empty<Principal>(); snsAdmins.add(root, fresh); fresh };
    };
    set.add(admin);
  };

  // Revoke one admin (US28), mirroring `inFlightRemove`: a missing root/entry is
  // a no-op and the now-empty set stays in place (reads back identically through
  // `getSnsAdmins`/`getMySnsAdminRoots`).
  func snsRemoveAdmin(root : Principal, admin : Principal) {
    switch (snsAdmins.get(root)) {
      case null {};
      case (?set) { ignore set.delete(admin) };
    };
  };

  func requireSnsAdmin(caller : Principal, root : Principal, method : Text) {
    if (not isSnsAdmin(caller, root)) {
      Runtime.trap(method # ": caller is not an admin for this SNS");
    };
  };

  // An SNS is "onboarded" once `snsSetup` (or the standalone
  // `snsSetProposalNeuron` twin) has recorded its proposal neuron;
  // `clearSnsState` drops it on deregister. Public SNS reads key off this.
  func isOnboardedSns(root : Principal) : Bool {
    switch (snsProposalNeuron.get(root)) {
      case null { false };
      case (?_) { true };
    };
  };

  // Read gate for the SNS query family: an onboarded SNS's cycle data is public,
  // anything else falls back to the admin check (which traps). The onboarded
  // test is a security control, not a display filter — `tracked` keys SNS roots
  // and user principals in the same map, and only the two writers above (both of
  // which resolve an SNS governance caller → root) can put a principal in
  // `snsProposalNeuron`, so a user principal never passes this gate.
  func requireSnsReadable(caller : Principal, root : Principal, method : Text) {
    if (isOnboardedSns(root)) return;
    requireSnsAdmin(caller, root, method);
  };

  // Per-top-up fee charge (US16). A single `icrc1_transfer` from the user's
  // TCYCLES deposit subaccount to `toSubaccount` on the backend — `null` is the
  // default account (the fee pool → LP, US16); a primary-admin deposit
  // subaccount is the redirected service-funding destination (US17). The
  // cycles-ledger fee is paid by the user out of the same subaccount. The
  // function never mutates state — the caller decides whether to record
  // `serviceFee = fee` or `serviceFee = 0; feeError = ?msg`.
  func chargeServiceFee(owner : Principal, fee : Nat, toSubaccount : ?Blob) : async { #ok; #err : Text } {
    if (fee == 0) return #ok;
    let ledger : ICRC1.Self = actor (Tokens.ledgerCanisterId(#TCYCLES).toText());
    try {
      let r = await ledger.icrc1_transfer({
        from_subaccount = ?Subaccount.ofPrincipal(owner);
        to = { owner = Principal.fromActor(self); subaccount = toSubaccount };
        amount = fee;
        fee = ?tcyclesLedgerFee();
        memo = null;
        created_at_time = null;
      });
      switch (r) {
        case (#Ok _)    { #ok };
        case (#Err err) { #err("fee transfer failed: " # debug_show err) };
      };
    } catch (e) {
      #err("tcycles ledger unreachable (fee transfer): " # e.message());
    };
  };

  // ---------------------------------------------------------------------------
  // Loyalty accounting helpers (US18). `settle` banks reward accrued since the
  // last checkpoint; `applyFeeCharge` is the single fee path both top-up passes
  // call — it settles, applies the rebate as a pure discount, charges only the
  // net, and books all accounting on success.
  // ---------------------------------------------------------------------------

  func accountOf(owner : Principal) : LoyaltyAccount {
    switch (loyalty.get(owner)) {
      case (?a) a;
      case null { Loyalty.empty() };
    };
  };

  // Bank any reward accrued since the last checkpoint into `accrued`, then
  // re-checkpoint rewardDebt to the current accumulator. Shares unchanged here.
  // Any banked credit lands in the owner's balance-event stream as
  // `#rebateSettled` — pure accounting, excluded from deposit reconstruction.
  func settle(owner : Principal) {
    let before = accountOf(owner);
    let after = Loyalty.settle(before, accRewardPerShare);
    if (after.accrued > before.accrued) {
      recordBalanceEvent(owner, #TCYCLES, after.accrued - before.accrued, #credit, #rebateSettled);
    };
    loyalty.add(owner, after);
  };

  // Settles the caller, applies the rebate as a pure discount, charges only the
  // net fee, and books all accounting on success. Returns (netCharged, rebateApplied, ?feeErr).
  // On transfer failure nothing is booked (0, 0, ?msg) — matches US16/17 semantics.
  func applyFeeCharge(owner : Principal, grossFee : Nat, toSubaccount : ?Blob, toService : Bool) : async (Nat, Nat, ?Text) {
    if (grossFee == 0) return (0, 0, null);
    settle(owner);
    let a0 = accountOf(owner);
    let rebate = Loyalty.rebateFor(a0, grossFee);
    let net = grossFee - rebate : Nat;
    // Reserve the rebate BEFORE the await. The per-pair `topUpsInFlight` guard
    // does not serialise two canisters of the same owner (timer firing vs a
    // manual `recordCyclesNow`), so two charges for one owner can interleave
    // their awaits. Reserving up-front makes the second charge see the reduced
    // `accrued`, preventing a double-spend of the same credit (and the
    // underflow trap `accrued - rebate` would otherwise hit). Restored on #err.
    loyalty.add(owner, Loyalty.reserveRebate(a0, rebate));
    switch (await chargeServiceFee(owner, net, toSubaccount)) {
      case (#ok) {
        settle(owner); // re-settle for any harvest during the await
        loyalty.add(owner, Loyalty.onChargeSuccess(accountOf(owner), accRewardPerShare, net));
        cumulativeRebatesGrantedTcycles += rebate;
        cumulativeFeesTcycles += net; // US16 counter == total shares; now net
        if (toService) {
          cumulativeServiceFundingTcycles += net; // US17 counter, now net
          if (net > 0) {
            switch (primaryAdmin) {
              case (?admin) { recordBalanceEvent(admin, #TCYCLES, net, #credit, #serviceFunding) };
              case null {};
            };
          };
        };
        (net, rebate, null);
      };
      case (#err msg) {
        settle(owner); // bank any harvest during the await…
        loyalty.add(owner, Loyalty.unreserveRebate(accountOf(owner), rebate)); // …then un-reserve
        (0, 0, ?msg);
      };
    };
  };

  // What `applyFeeCharge` would actually charge this owner right now, without
  // mutating the account — `Loyalty.settle` is pure, so this banks nothing and
  // reserves nothing. Used by the affordability gate so a rebated owner is not
  // pushed into the swap path over credit they will never be asked to pay.
  // The real settle + reserve still happens inside `applyFeeCharge`; a
  // concurrent charge for the same owner between the two can consume the credit
  // and leave the actual net higher, which lands as a `feeError` on an
  // otherwise-successful top-up — the same rare-race outcome the gate has
  // always tolerated.
  func netFeeFor(owner : Principal, grossFee : Nat) : Nat {
    let settled = Loyalty.settle(accountOf(owner), accRewardPerShare);
    grossFee - Loyalty.rebateFor(settled, grossFee) : Nat;
  };

  // Live read of the fee pool (the backend's default TCYCLES account). Ground
  // truth for the LP drain + admin LP info; throws collapse to 0.
  func feePoolBalance() : async Nat {
    let ledger : ICRC1.Self = actor (Tokens.ledgerCanisterId(#TCYCLES).toText());
    try {
      await ledger.icrc1_balance_of({
        owner = Principal.fromActor(self);
        subaccount = null;
      });
    } catch (_) { 0 };
  };

  // Reads the owner's TCYCLES deposit-subaccount balance — mirror of
  // `icpBalanceOf`, same throw-to-0 shape. Used by the fee-affordability gate.
  func tcyclesBalanceOf(owner : Principal) : async Nat {
    let ledger : ICRC1.Self = actor (Tokens.ledgerCanisterId(#TCYCLES).toText());
    try {
      await ledger.icrc1_balance_of({
        owner = Principal.fromActor(self);
        subaccount = ?Subaccount.ofPrincipal(owner);
      });
    } catch (_) { 0 };
  };

  // Wait for a saga delivery to actually reach the owner's deposit subaccount.
  //
  // ICPSwap's `withdrawToSubaccount` returns `#ok` the moment the transfer is
  // ENQUEUED, not when it settles: the pool drains its withdraw queue from a
  // timer, one item per ~500ms plus that item's own ledger round-trip, on a
  // queue shared with every other caller of the pool. Retrying the
  // cycles-ledger withdraw straight after the saga therefore races that queue —
  // and loses whenever one owner has several participants in a single saga,
  // which every SNS root does (its whole fleet sits under one principal, so
  // each canister is a separate queue item behind the last).
  //
  // Each poll is itself a ledger round-trip, so the bound is a duration of a
  // few seconds, not a spin. Returns the last balance observed; the caller
  // decides what a short balance means.
  func awaitTcyclesSettled(owner : Principal, needed : Nat) : async Nat {
    var balance = await tcyclesBalanceOf(owner);
    var polls : Nat = 0;
    while (balance < needed and polls < tunable(SETTLE_POLL_ATTEMPTS)) {
      polls += 1;
      balance := await tcyclesBalanceOf(owner);
    };
    balance;
  };

  // Fee-routing decision for a top-up firing (US17). Resolved once per
  // `runTopUps` invocation (decision 4) so every fee in the batch targets the
  // same destination and the primary-admin subaccount is read only once. When a
  // primary admin is set, the threshold is non-zero, and that admin's deposit
  // subaccount is below the threshold, `subaccount` is the admin's deposit
  // subaccount and `toService` is true; otherwise `subaccount = null` (the fee
  // pool, default account) and `toService` is false.
  func resolveFeeRouting() : async Types.FeeRouting {
    switch (primaryAdmin) {
      case null { { subaccount = null; toService = false; subaccountBalance = 0 } };
      case (?admin) {
        let bal = await tcyclesBalanceOf(admin);
        if (settings.serviceFundingThresholdTcycles > 0 and bal < settings.serviceFundingThresholdTcycles) {
          { subaccount = ?Subaccount.ofPrincipal(admin); toService = true; subaccountBalance = bal };
        } else {
          { subaccount = null; toService = false; subaccountBalance = bal };
        };
      };
    };
  };

  // Performs the direct cycles-ledger withdraw and returns a structured
  // outcome to the caller. Sets the per-pair in-flight guard before the await
  // and leaves it set on return — the caller (`runTopUps`) clears it AFTER
  // recording the outcome, so a concurrent `removeCanister` cannot slip in
  // between the await's resumption and the `recordTopUp` write and leak a
  // zombie history row. The `#insufficientFunds` outcome also leaves the flag
  // set: those pairs flow into Pass 2's saga retry, which clears the flag
  // after its own `recordTopUp`.
  //   - `#ok n`               : block index — record success, then clear flag.
  //   - `#insufficientFunds`  : candidate for the pass-2 group swap; flag stays
  //                             set until Pass 2 records and clears.
  //   - `#fail msg`           : non-recoverable; record as #err msg, then clear.
  //   - `#skipped`            : silent skip, the guard fired (flag was never
  //                             added by this call, so the caller must NOT
  //                             clear it).
  func attemptDirectTopUp(
    owner : Principal,
    canisterId : Principal,
    amount : Nat,
    serviceFee : Nat,
    locks : FiringLocks,
  ) : async Types.DirectTopUpOutcome {
    if (inFlightContains(owner, canisterId)) return #skipped;
    inFlightTake(locks, owner, canisterId);

    // Fee-affordability gate (decision 2): only deliver when the subaccount
    // also covers the service fee + both ledger fees, so a thin balance can't
    // make the withdraw succeed while the fee transfer fails (free service).
    // Below threshold behaves exactly like the cycles ledger's own
    // InsufficientFunds — the pair falls into Pass 2's fee-inclusive deficit.
    // `serviceFee` here is the NET fee the owner will actually be asked for,
    // i.e. gross minus any loyalty rebate (US18) — see `netFeeFor` for why
    // peeking at the credit here is safe. Gating on the GROSS instead (the
    // original, deliberately conservative reading) sends owners into the pass-2
    // swap over a fee their accrued credit already covers, so a rebate made the
    // saga — and its withdraw-queue race — fire when a direct top-up would have
    // worked.
    let needed = SwapMath.directTopUpNeeded(amount, serviceFee, tcyclesLedgerFee());
    let balance = await tcyclesBalanceOf(owner);
    if (balance < needed) { return #insufficientFunds { balance } };

    try {
      let result = await cyclesLedger.withdraw({
        from_subaccount = ?Subaccount.ofPrincipal(owner);
        to = canisterId;
        amount;
        created_at_time = null;
      });
      switch (result) {
        case (#Ok blockIndex) { #ok blockIndex };
        case (#Err(#InsufficientFunds { balance })) {
          #insufficientFunds { balance };
        };
        case (#Err err) { #fail(Errors.withdraw(err)) };
      };
    } catch (e) {
      #fail("cycles ledger unreachable: " # e.message());
    };
  };

  // ---------------------------------------------------------------------------
  // Group-swap saga (US12). Aggregate demand → quote loop with ICP-affordability
  // drop-out → per-participant icrc1_transfer + icrc2_approve + pool.depositFrom
  // → single pool.swap → proportional split-deliver via pool.withdrawToSubaccount
  // → caller retries the cycles-ledger withdraw per participant.
  // ---------------------------------------------------------------------------

  // Saga resolutions are accumulated into a List of tuples and returned as
  // an immutable `[(owner, canisterId, SwapResolution)]` — `async` return
  // types must be shared, so a mutable Map can't cross the saga's async
  // boundary back to the orchestrator. The orchestrator's lookup is O(N)
  // linear search, fine for the small participant counts a single firing
  // produces.
  func putResolution(
    resolutions : List.List<Types.ResolutionEntry>,
    owner : Principal,
    canisterId : Principal,
    resolution : Types.SwapResolution,
  ) {
    resolutions.add((owner, canisterId, resolution));
  };

  func findResolution(
    resolutions : [Types.ResolutionEntry],
    owner : Principal,
    canisterId : Principal,
  ) : ?Types.SwapResolution {
    for ((o, c, r) in resolutions.vals()) {
      if (Principal.equal(o, owner) and Principal.equal(c, canisterId)) {
        return ?r;
      };
    };
    null;
  };

  // Reads the owner's ICP deposit subaccount balance. Returns 0 on a thrown
  // call so a transient ICP-ledger blip drops the participant cleanly rather
  // than cascading the saga.
  func icpBalanceOf(owner : Principal) : async Nat {
    let icpLedger : ICRC1.Self = actor (Tokens.ledgerCanisterId(#ICP).toText());
    try {
      await icpLedger.icrc1_balance_of({
        owner = Principal.fromActor(self);
        subaccount = ?Subaccount.ofPrincipal(owner);
      });
    } catch (_) { 0 };
  };

  // Will the pool serve our update calls right now? ICPSwap pauses a pool by
  // flipping `available` off; its queries (`quote`, `refreshIncome`, …) keep
  // answering while every update traps, so pool-mutating sagas check this
  // before spending ledger fees on a deposit that cannot land.
  func swapPoolUsable() : async { #ok; #err : Text } {
    try {
      let state = await poolAvailabilityState();
      if (SwapMath.poolUsableBy(state, Principal.fromActor(self))) { #ok } else {
        #err("swap pool unavailable (paused by ICPSwap)");
      };
    } catch (e) { #err("swap pool unreachable (availability): " # e.message()) };
  };

  // Its own message: a pool reply that fails to decode traps in the callback,
  // which the catch above could not see; here it arrives as a reject.
  func poolAvailabilityState() : async { available : Bool; whiteList : [Principal] } {
    await icpSwapPool().getAvailabilityState();
  };

  // Probes the pool's `quote` for a seed `amountIn` and arithmetically
  // inverts to compute the input ICP that yields `targetTcyclesOut`. ICPSwap
  // V3 returns unspent input back on the swap itself, so a probe-and-invert
  // is sufficient — no need to bisect.
  func quoteGroupSwap(targetTcyclesOut : Nat) : async {
    #ok : Nat;
    #err : Text;
  } {
    if (targetTcyclesOut == 0) return #ok 0;
    // A paused pool still quotes, so without this the rate gate would pick a
    // swap whose deposit then traps. An `#err` here routes the batch to mint.
    switch (await swapPoolUsable()) {
      case (#err msg) { return #err msg };
      case (#ok) {};
    };
    // Probe with a fixed 1 ICP (e8s). `quoteInvert` cancels the seed for the
    // pool's (near-linear) V3 quote, so the probe only needs to be ICP-scale
    // and within pool liquidity. Sizing it from the cycles-denominated target
    // mis-scaled the seed by ~xpe (a multi-thousand-ICP probe the pool can't
    // quote, returning 0), which wrongly forced the mint route every firing.
    let seedIcp : Nat = 100_000_000;
    let result = try {
      await icpSwapPool().quote({
        amountIn = seedIcp.toText();
        zeroForOne = true;
        amountOutMinimum = "0";
      });
    } catch (e) {
      return #err("swap pool unreachable (quote): " # e.message());
    };
    switch (result) {
      case (#err e) { #err(Errors.pool(e, "quote")) };
      case (#ok quotedOut) {
        if (quotedOut == 0) {
          #err("quote returned zero output");
        } else {
          #ok(SwapMath.quoteInvert(seedIcp, targetTcyclesOut, quotedOut));
        };
      };
    };
  };

  // The CMC's flat ICP→cycles rate, in cycles per ICP e8s (US30). Identity:
  // cycles/ICP `= (xpe / 10_000)·10¹² = xpe·10⁸`, and `1 ICP = 10⁸ e8s`, so per
  // e8s the rate is exactly `xdr_permyriad_per_icp`. Returns `#err` if the CMC
  // is unreachable so the rate gate can fall back to the swap path.
  func cmcCyclesPerE8s() : async { #ok : Nat; #err : Text } {
    try {
      let r = await cmc.get_icp_xdr_conversion_rate();
      #ok(Nat64.toNat(r.data.xdr_permyriad_per_icp));   // cycles per e8s == xpe
    } catch (e) { #err("cmc unreachable (rate): " # e.message()) };
  };

  // Stages a participant's ICP into the pool. ICPSwap V3's `depositFrom`
  // pulls from `(caller, null)` (the backend's default account), so the
  // saga first icrc1_transfers funds from the user's ICP subaccount to the
  // backend's default account, then approves + depositFrom's `share` to
  // the pool. Total ICP debited from the user subaccount =
  // `share + 3 * icpLedgerFee()` (one fee on the staging transfer, one on the
  // approve, one on the pool's icrc2_transfer_from). Returns the amount
  // actually credited inside the pool on success.
  //
  // If the leg aborts after staging, the staged ICP is sent back to the
  // owner's subaccount (`unstageIcp`) instead of being left in the backend's
  // default account. `#err` = staging/approve failed (pool never called).
  // `#poolFailed` = `depositFrom` failed: `refunded` says the ICP is back with
  // the owner (so the caller may mint instead), `trapped` that the pool itself
  // trapped or was unreachable rather than returning an error. `poolErr` is the
  // pool's error alone; `reason` adds where the ICP is when it was not refunded.
  func prepareAndDepositIcp(owner : Principal, share : Nat) : async {
    #ok : Nat;
    #err : Text;
    #poolFailed : { poolErr : Text; reason : Text; trapped : Bool; refunded : Bool };
  } {
    let icpLedger : ICRC1.Self = actor (Tokens.ledgerCanisterId(#ICP).toText());
    let icpLedger2 : ICRC2.Self = actor (Tokens.ledgerCanisterId(#ICP).toText());
    // The refund decision reads this pool's allowance, so pin the pool for the
    // whole leg — `setIcpSwapPool` may re-point `swapPoolId` across an await.
    let poolId = swapPoolId;
    let stagingAmount : Nat = share + 2 * icpLedgerFee();
    let stageOutcome = try {
      let r = await icpLedger.icrc1_transfer({
        from_subaccount = ?Subaccount.ofPrincipal(owner);
        to = { owner = Principal.fromActor(self); subaccount = null };
        amount = stagingAmount;
        fee = ?icpLedgerFee();
        memo = null;
        created_at_time = null;
      });
      switch (r) {
        case (#Ok _) { #ok };
        case (#Err err) { #err("stage transfer failed: " # debug_show err) };
      };
    } catch (e) {
      #err("icp ledger unreachable (stage transfer): " # e.message());
    };
    switch (stageOutcome) {
      case (#err msg) { return #err msg };
      case (#ok) {};
    };
    let approveOutcome = try {
      let r = await icpLedger2.icrc2_approve({
        from_subaccount = null;
        spender = { owner = poolId; subaccount = null };
        amount = share + icpLedgerFee();
        expected_allowance = null;
        // Short-lived: an aborted leg would otherwise leave the pool a standing
        // allowance over this account, which also holds harvest ICP.
        expires_at = ?Nat64.fromNat(Int.abs(Time.now()) + DEPOSIT_APPROVE_TTL_NS);
        fee = ?icpLedgerFee();
        memo = null;
        created_at_time = null;
      });
      switch (r) {
        case (#Ok _) { #ok };
        case (#Err err) { #err("approve failed: " # debug_show err) };
      };
    } catch (e) {
      #err("icp ledger unreachable (approve): " # e.message());
    };
    switch (approveOutcome) {
      // No depositFrom was issued, so the pool cannot have pulled anything.
      case (#err msg) { return #err(msg # "; " # unstageNote(await unstageIcp(owner, share), share)) };
      case (#ok) {};
    };
    if (not Principal.equal(poolId, swapPoolId)) {
      // Re-pointed during the approve: the pool was never called.
      return #err("swap pool re-pointed mid-deposit; " # unstageNote(await unstageIcp(owner, share), share));
    };
    let depositResult : { #ok : Nat; #err : Text; #trapped : Text } = try {
      switch (
        await icpSwapPool().depositFrom({
          token = Tokens.ledgerCanisterId(#ICP).toText();
          amount = share;
          fee = icpLedgerFee();
        })
      ) {
        case (#err e) { #err(Errors.pool(e, "depositFrom")) };
        case (#ok credited) { #ok credited };
      };
    } catch (e) {
      #trapped("swap pool unreachable (depositFrom): " # e.message());
    };
    let (poolMsg, trapped) = switch (depositResult) {
      case (#ok credited) { return #ok credited };
      case (#err msg) { (msg, false) };
      case (#trapped msg) { (msg, true) };
    };
    // The pool credited nothing, but a trap after its transfer_from would
    // still have moved the ICP. Refund only if the allowance proves it did not
    // (pulling `share` spends `share + fee` of it); otherwise leave the funds
    // for the operator rather than refund from a balance that may lack them.
    if (not (await poolIcpAllowanceAtLeast(poolId, share + icpLedgerFee()))) {
      return #poolFailed {
        poolErr = poolMsg;
        reason = poolMsg # "; staged ICP not refunded: the pool may have pulled it (" # share.toText() # " e8s)";
        trapped;
        refunded = false;
      };
    };
    switch (await unstageIcp(owner, share)) {
      case (#ok) { #poolFailed { poolErr = poolMsg; reason = poolMsg; trapped; refunded = true } };
      case (#err why) {
        #poolFailed { poolErr = poolMsg; reason = poolMsg # "; " # unstageNote(#err why, share); trapped; refunded = false };
      };
    };
  };

  // Return `share` of staged ICP from the backend's default account to the
  // owner's subaccount. Staging left `share + fee` there after the approve fee
  // (`share + 2·fee` if the approve failed before charging), so this transfer
  // never draws on other funds in the default account. The owner nets three
  // ledger fees for the aborted leg.
  func unstageIcp(owner : Principal, share : Nat) : async { #ok; #err : Text } {
    let icpLedger : ICRC1.Self = actor (Tokens.ledgerCanisterId(#ICP).toText());
    try {
      switch (
        await icpLedger.icrc1_transfer({
          from_subaccount = null;
          to = {
            owner = Principal.fromActor(self);
            subaccount = ?Subaccount.ofPrincipal(owner);
          };
          amount = share;
          fee = ?icpLedgerFee();
          memo = null;
          created_at_time = null;
        })
      ) {
        case (#Ok _) { #ok };
        case (#Err err) { #err("refund failed: " # debug_show err) };
      };
    } catch (e) { #err("icp ledger unreachable (refund): " # e.message()) };
  };

  func unstageNote(r : { #ok; #err : Text }, share : Nat) : Text {
    switch (r) {
      case (#ok) { "staged ICP refunded" };
      case (#err why) {
        "staged ICP not refunded (" # why # "); " # share.toText() # " e8s held in the backend's default ICP account";
      };
    };
  };

  // Is the backend's ICP allowance to `poolId` still at least `expected`? An
  // unreadable (or expired, which reads as 0) allowance counts as "no":
  // callers use this to prove the pool did not pull funds, so doubt must not
  // read as proof.
  func poolIcpAllowanceAtLeast(poolId : Principal, expected : Nat) : async Bool {
    let icpLedger2 : ICRC2.Self = actor (Tokens.ledgerCanisterId(#ICP).toText());
    try {
      let a = await icpLedger2.icrc2_allowance({
        account = { owner = Principal.fromActor(self); subaccount = null };
        spender = { owner = poolId; subaccount = null };
      });
      a.allowance >= expected;
    } catch (_) { false };
  };

  // Returns the pool credit back to the owner's ICP subaccount on a swap
  // failure. `#recovered` means the funds landed in the subaccount; `#stuck`
  // means they're still credited to the backend inside the pool.
  func recoverIcpForParticipant(owner : Principal, amount : Nat) : async {
    #recovered;
    #stuck;
  } {
    let failure = try {
      let r = await icpSwapPool().withdrawToSubaccount({
        token = Tokens.ledgerCanisterId(#ICP).toText();
        fee = icpLedgerFee();
        amount;
        subaccount = Subaccount.ofPrincipal(owner);
      });
      switch (r) {
        case (#ok _) { return #recovered };
        case (#err e) { Errors.pool(e, "withdrawToSubaccount") };
      };
    } catch (e) { "swap pool unreachable (withdrawToSubaccount): " # e.message() };
    log(#error, #swap, "ICP recovery failed for " # owner.toText() # ": " # amount.toText() # " e8s left credited to the backend inside the ICPSwap pool (" # failure # ")", null);
    #stuck;
  };

  // The saga itself. Returns the per-participant resolutions as an
  // immutable array; the orchestrator walks them, retries the cycles-ledger
  // withdraw per successful participant, and records each `TopUp`. Survivors
  // the pool refuses before their ICP reaches it come back in `mintFallback`
  // instead (see `Types.GroupSwapResult`).
  func runGroupSwap(initialDemand : [Types.SwapDemand]) : async Types.GroupSwapResult {
    let resolutions = List.empty<Types.ResolutionEntry>();
    let mintFallback = List.empty<Types.SwapDemand>();
    var fallbackReason : Text = "";
    func result() : Types.GroupSwapResult {
      { resolutions = resolutions.toArray(); mintFallback = mintFallback.toArray(); fallbackReason };
    };
    if (initialDemand.size() == 0) return result();

    // ---- Quote loop with affordability drop-out (decisions 4 & 5 step 2) ----
    var survivors : [Types.SwapDemand] = initialDemand;
    var quotedInputIcp : Nat = 0;
    label quoteLoop loop {
      let groupDemand = SwapMath.sumDeficits(survivors);
      if (groupDemand == 0) { quotedInputIcp := 0; break quoteLoop };
      // `targetOut` adds a flat `tcyclesLedgerFee()` per surviving participant on
      // top of the 10% buffer. Reason: each participant's `pool.withdrawToSubaccount`
      // deducts `tcyclesLedgerFee()` from `share` before crediting the user's
      // subaccount, so the landed amount is `share - tcyclesLedgerFee()`. Without
      // the per-participant correction, a small deficit (≲ 10 × tcyclesLedgerFee())
      // leaves the post-withdraw TCYCLES balance below the cycles-ledger retry
      // amount + fee, even after a successful swap.
      let targetOut = SwapMath.overPurchaseTarget(groupDemand, survivors.size(), tcyclesLedgerFee());
      let quote = try { await quoteGroupSwap(targetOut) } catch (e) {
        #err("swap pool quote failed: " # e.message());
      };
      let quotedInput = switch (quote) {
        case (#err msg) {
          // Whole-group quote failure (pool paused or unreachable): no ICP has
          // moved yet, so every survivor falls back to minting.
          for (d in survivors.vals()) { mintFallback.add(d) };
          fallbackReason := "group quote failed: " # msg;
          return result();
        };
        case (#ok n) { n };
      };

      let kept = List.empty<Types.SwapDemand>();
      var dropped : Nat = 0;
      // One shared ICP pot per owner, for the same reason the TCYCLES deficits
      // are allocated from a per-owner pot: deposit subaccounts are keyed by
      // OWNER, so every participant of one owner funds its share from the same
      // balance. Checking each share against the full balance independently let
      // an owner who could afford ONE share pass all k checks, and the later
      // `prepareAndDepositIcp` calls then failed on a balance the earlier ones
      // had already spent. Re-created per pass, so a re-quote re-reads balances
      // exactly as before.
      let icpPot = Map.empty<Principal, Nat>();
      for (d in survivors.vals()) {
        let share = SwapMath.proportionalShare(quotedInput, d.deficit, groupDemand);
        let need = share + 3 * icpLedgerFee();
        let pot = switch (icpPot.get(d.owner)) {
          case (?p) p;
          case null { await icpBalanceOf(d.owner) };
        };
        let (shortfall, potAfter) = SwapMath.drawFromBalance(need, pot);
        if (shortfall > 0) {
          // Dropped, so this share is never spent — the pot carries forward
          // intact for this owner's remaining (possibly smaller) participants.
          icpPot.add(d.owner, pot);
          putResolution(
            resolutions,
            d.owner,
            d.canisterId,
            {
              icpContribution = 0;
              tcyclesDelivered = 0;
              outcome = #err(
                "insufficient ICP for proportional share: needed "
                # need.toText()
                # ", had "
                # pot.toText()
              );
            },
          );
          dropped += 1;
        } else {
          icpPot.add(d.owner, potAfter);
          kept.add(d);
        };
      };
      if (dropped == 0) {
        quotedInputIcp := quotedInput;
        break quoteLoop;
      };
      survivors := kept.toArray();
    };
    if (survivors.size() == 0) return result();

    // ---- Step 3: per-participant stage + approve + depositFrom ----
    type Staged = { demand : Types.SwapDemand; deposited : Nat };
    let deposited = List.empty<Staged>();
    let groupDemand = SwapMath.sumDeficits(survivors);
    // Set once the pool traps or is unreachable on a deposit: the rest of the
    // batch is minted for rather than staged into a pool that is down. A pool
    // `#err` return is that participant's own failure and does not set it.
    var poolDown = false;
    for (d in survivors.vals()) {
      if (poolDown) {
        mintFallback.add(d);
      } else {
        let share = SwapMath.proportionalShare(quotedInputIcp, d.deficit, groupDemand);
        switch (await prepareAndDepositIcp(d.owner, share)) {
          case (#err msg) {
            putResolution(
              resolutions,
              d.owner,
              d.canisterId,
              {
                icpContribution = 0;
                tcyclesDelivered = 0;
                outcome = #err msg;
              },
            );
          };
          case (#poolFailed f) {
            // This failure sends participants to the mint — itself when
            // refunded, the rest of the batch when the pool trapped.
            if (f.refunded or f.trapped) { fallbackReason := f.poolErr };
            if (f.refunded) {
              // ICP is back in the owner's subaccount, so minting can fund it.
              mintFallback.add(d);
            } else {
              putResolution(
                resolutions,
                d.owner,
                d.canisterId,
                {
                  icpContribution = 0;
                  tcyclesDelivered = 0;
                  outcome = #err(f.reason);
                },
              );
            };
            if (f.trapped) { poolDown := true };
          };
          case (#ok credited) {
            deposited.add({ demand = d; deposited = credited });
          };
        };
      };
    };
    if (deposited.size() == 0) return result();

    // ---- Step 4: single pool.swap call ----
    // amountIn = sum of actual depositedSurvivors' contributions. The floor
    // (`amountOutMinimum`) is the bare aggregate: enough TCYCLES so that
    // after each `withdrawToSubaccount` debits its `tcyclesLedgerFee()`, the
    // credited totals still cover `survivingDemand`. It is intentionally
    // below the over-purchase target that sized `totalIcpIn` (step 2's
    // `quotedInput` aimed for 1.1 × demand + n × fee); the 10% gap is the
    // slippage cushion the `SWAP_OVER_PURCHASE` buffer exists for. Returns
    // between this floor and the target are acceptable — excess TCYCLES
    // land in user subaccounts and reduce the next firing's pass-1 cost.
    // Only catastrophic slippage (>10%) aborts and triggers per-participant
    // ICP recovery below.
    var totalIcpIn : Nat = 0;
    var survivingDemand : Nat = 0;
    for (s in deposited.values()) {
      totalIcpIn += s.deposited;
      survivingDemand += s.demand.deficit;
    };
    let amountOutMinimum = survivingDemand + deposited.size() * tcyclesLedgerFee();
    let swapOutcome = try {
      await icpSwapPool().swap({
        amountIn = totalIcpIn.toText();
        zeroForOne = true;
        amountOutMinimum = amountOutMinimum.toText();
      });
    } catch (e) {
      // Swap call failed before any TCYCLES landed — recover each survivor's ICP.
      log(#error, #swap, "group swap failed: pool unreachable (swap): " # e.message() # "; returning ICP to " # deposited.size().toText() # " participant(s)", null);
      for (s in deposited.values()) {
        let recovery = await recoverIcpForParticipant(s.demand.owner, s.deposited);
        let outcome = switch (recovery) {
          case (#recovered) {
            #err("group swap failed: pool unreachable (swap): " # e.message());
          };
          case (#stuck) {
            #stuckInPool { token = "ICP"; amount = s.deposited };
          };
        };
        putResolution(
          resolutions,
          s.demand.owner,
          s.demand.canisterId,
          {
            icpContribution = s.deposited;
            tcyclesDelivered = 0;
            outcome;
          },
        );
      };
      return result();
    };
    let amountOut = switch (swapOutcome) {
      case (#err e) {
        let msg = Errors.pool(e, "swap");
        log(#error, #swap, "group swap failed: " # msg # "; returning ICP to " # deposited.size().toText() # " participant(s)", null);
        for (s in deposited.values()) {
          let recovery = await recoverIcpForParticipant(s.demand.owner, s.deposited);
          let outcome = switch (recovery) {
            case (#recovered) { #err("group swap failed: " # msg) };
            case (#stuck) {
              #stuckInPool { token = "ICP"; amount = s.deposited };
            };
          };
          putResolution(
            resolutions,
            s.demand.owner,
            s.demand.canisterId,
            {
              icpContribution = s.deposited;
              tcyclesDelivered = 0;
              outcome;
            },
          );
        };
        return result();
      };
      case (#ok n) { n };
    };

    // ---- Step 5: proportional split-deliver via withdrawToSubaccount ----
    let depositedArr = deposited.toArray();
    let shares = SwapMath.splitWithRemainder(Array.map<Staged, Nat>(depositedArr, func(s) { s.deposited }), amountOut);
    var i : Nat = 0;
    while (i < depositedArr.size()) {
      let s = depositedArr[i];
      let share = shares[i];
      let outcome = try {
        let r = await icpSwapPool().withdrawToSubaccount({
          token = Tokens.ledgerCanisterId(#TCYCLES).toText();
          fee = tcyclesLedgerFee();
          amount = share;
          subaccount = Subaccount.ofPrincipal(s.demand.owner);
        });
        switch (r) {
          case (#ok _) {
            // The pool's `withdrawToSubaccount` debits `share` from the pool
            // balance but credits `share - tcyclesLedgerFee()` to the user's
            // subaccount (the ledger fee comes out of the transfer). Record
            // the actual landed amount so the UI's "ICP → T" line matches
            // what shows up in the user's deposit balance.
            let landed : Nat = if (share > tcyclesLedgerFee()) {
              share - tcyclesLedgerFee() : Nat;
            } else { 0 };
            {
              icpContribution = s.deposited;
              tcyclesDelivered = landed;
              outcome = #ok : {
                #ok;
                #err : Text;
                #stuckInPool : { token : Text; amount : Nat };
              };
            };
          };
          case (#err e) {
            log(#error, #swap, "TCYCLES delivery failed for " # s.demand.owner.toText() # ": " # NumFmt.tcyclesE12s(share) # " left credited to the backend inside the ICPSwap pool (" # Errors.pool(e, "withdrawToSubaccount") # ")", null);
            {
              icpContribution = s.deposited;
              tcyclesDelivered = 0;
              outcome = #stuckInPool { token = "TCYCLES"; amount = share };
            };
          };
        };
      } catch (e) {
        log(#error, #swap, "TCYCLES delivery failed for " # s.demand.owner.toText() # ": " # NumFmt.tcyclesE12s(share) # " left credited to the backend inside the ICPSwap pool (swap pool unreachable (withdrawToSubaccount): " # e.message() # ")", null);
        {
          icpContribution = s.deposited;
          tcyclesDelivered = 0;
          outcome = #stuckInPool { token = "TCYCLES"; amount = share };
        };
      };
      putResolution(resolutions, s.demand.owner, s.demand.canisterId, outcome);
      i += 1;
    };
    result();
  };

  // The direct-mint saga (US30). Routed to instead of `runGroupSwap` when the
  // CMC's flat rate beats the pool's effective rate. Returns the same
  // `[ResolutionEntry]` shape so the post-saga retry + record loop consumes it
  // unchanged. Sequential per participant — the CMC has no slippage, so unlike
  // the swap there is nothing to batch. Each participant's deficit (+10% buffer,
  // shared with the swap path) is minted into their TCYCLES deposit subaccount,
  // exactly where the swap path delivers, so only the deficit is bought from ICP.
  func runGroupMint(initialDemand : [Types.SwapDemand], xpe : Nat) : async [Types.ResolutionEntry] {
    let resolutions = List.empty<Types.ResolutionEntry>();
    if (initialDemand.size() == 0) return resolutions.toArray();
    let icpLedger : ICRC1.Self = actor (Tokens.ledgerCanisterId(#ICP).toText());
    for (d in initialDemand.vals()) {
      let resolution = await mintForParticipant(icpLedger, d, xpe);
      // Operational record of the mint's actual amounts/outcome — without this
      // a failed mint surfaces only as a downstream "insufficient tcycles".
      let (lvl, detail) : (LogLevel, Text) = switch (resolution.outcome) {
        case (#ok) {
          (#info, "minted " # resolution.tcyclesDelivered.toText() # " cycles for " # resolution.icpContribution.toText() # " e8s ICP");
        };
        case (#err msg) {
          (#error, "failed (" # msg # "), icp contributed " # resolution.icpContribution.toText() # " e8s");
        };
        case (#stuckInPool s) {
          (#error, "minted " # s.amount.toText() # " " # s.token # " but deposit failed (stuck in backend)");
        };
      };
      log(lvl, #swap, "mint " # d.canisterId.toText() # " for " # d.owner.toText() # ": " # detail, null);
      putResolution(resolutions, d.owner, d.canisterId, resolution);
    };
    resolutions.toArray();
  };

  // One participant's mint: size the buy, gate on affordability, transfer ICP to
  // the CMC's top-up subaccount for the backend, notify, then re-wrap the minted
  // cycles as TCYCLES in the participant's deposit subaccount. Returns the same
  // per-participant `SwapResolution` shape `runGroupSwap` produces. A `return`
  // per failure is the mint analog of the swap path's per-participant drop.
  func mintForParticipant(icpLedger : ICRC1.Self, d : Types.SwapDemand, xpe : Nat) : async Types.SwapResolution {
    // 1–2. Target tcycles (deficit + 10% buffer) and the ICP e8s it costs at
    //      rate `xpe` (ceil-divide so the buy never under-funds the target).
    let target = (d.deficit * SwapMath.OVER_PURCHASE_NUM) / SwapMath.OVER_PURCHASE_DEN;
    let icpNeeded = SwapMath.mintIcpNeeded(target, xpe);
    // 3. Affordability — same gate shape as the swap path.
    let balance = await icpBalanceOf(d.owner);
    if (balance < icpNeeded + icpLedgerFee()) {
      return {
        icpContribution = 0;
        tcyclesDelivered = 0;
        outcome = #err(
          "insufficient ICP for mint: needed "
          # (icpNeeded + icpLedgerFee()).toText()
          # ", had "
          # balance.toText()
        );
      };
    };
    // 4. Transfer the ICP to the CMC's top-up account for the backend.
    let transferResult = try {
      await icpLedger.icrc1_transfer({
        from_subaccount = ?Subaccount.ofPrincipal(d.owner);
        to = {
          owner = cmcCanisterId;
          subaccount = ?Subaccount.ofPrincipal(Principal.fromActor(self));
        };
        amount = icpNeeded;
        fee = ?icpLedgerFee();
        memo = ?MEMO_TOP_UP_CANISTER;
        created_at_time = null;
      });
    } catch (e) {
      return {
        icpContribution = 0;
        tcyclesDelivered = 0;
        outcome = #err("icp ledger unreachable (mint transfer): " # e.message());
      };
    };
    let blockIndex : Nat = switch (transferResult) {
      case (#Ok n) { n };
      case (#Err err) {
        return {
          icpContribution = 0;
          tcyclesDelivered = 0;
          outcome = #err("mint transfer failed: " # debug_show err);
        };
      };
    };
    // 5. Notify the CMC. On failure the ICP is parked under the backend's CMC
    //    subaccount (operator-recoverable); the block index is the ICP-ledger
    //    block (a Nat) converted to Nat64.
    let notifyResult = try {
      await cmc.notify_top_up({
        block_index = Nat64.fromNat(blockIndex);
        canister_id = Principal.fromActor(self);
      });
    } catch (e) {
      return {
        icpContribution = icpNeeded;
        tcyclesDelivered = 0;
        outcome = #err("mint notify failed: " # e.message());
      };
    };
    let minted : Nat = switch (notifyResult) {
      case (#Ok m) { m };
      case (#Err err) {
        return {
          icpContribution = icpNeeded;
          tcyclesDelivered = 0;
          outcome = #err("mint notify failed: " # debug_show err);
        };
      };
    };
    // 6. Re-wrap the minted raw cycles as TCYCLES in the participant's subaccount.
    try {
      ignore await (with cycles = minted) cyclesLedger.deposit({
        to = {
          owner = Principal.fromActor(self);
          subaccount = ?Subaccount.ofPrincipal(d.owner);
        };
        memo = null;
      });
      { icpContribution = icpNeeded; tcyclesDelivered = minted; outcome = #ok };
    } catch (_) {
      // Cycles minted but retained in the backend's balance (not the pool) —
      // `source = #mint` flags this as a backend-stuck case to the UI.
      {
        icpContribution = icpNeeded;
        tcyclesDelivered = 0;
        outcome = #stuckInPool { token = "cycles"; amount = minted };
      };
    };
  };

  // Where a `#stuckInPool` outcome left the funds. Only the mint path parks raw
  // "cycles" (in the backend's own balance); the swap path's ICP and TCYCLES
  // stay credited to the backend inside the ICPSwap pool.
  func stuckNote(stuck : { token : Text; amount : Nat }) : Text {
    if (stuck.token == "cycles") {
      "minted " # stuck.amount.toText() # " cycles but the deposit failed (held in the backend's cycle balance)";
    } else {
      let amount = if (stuck.token == "ICP") { stuck.amount.toText() # " e8s ICP" } else { NumFmt.tcyclesE12s(stuck.amount) # " TCYCLES" };
      amount # " left credited to the backend inside the ICPSwap pool";
    };
  };

  // Orchestrator wired into `performCycleCheck` and `recordCyclesNow`. Runs
  // the top-up run (`runTopUpsLocked`) as its own message, so a throw or trap
  // anywhere in it (a pool reply that fails to decode traps, for one) comes
  // back here as an error, then releases every lock the run still holds.
  // Without this an aborted run left its canisters' in-flight flags set, and
  // they were skipped silently (no top-up, log or history) until the next
  // upgrade.
  func runTopUps(candidates : [(Principal, Principal, Nat)]) : async () {
    if (candidates.size() == 0) return;
    let locks : FiringLocks = { pairs = Map.empty<Text, (Principal, Principal)>(); var saga = false };
    try {
      await runTopUpsLocked(candidates, locks);
    } catch (e) {
      log(#error, #topUp, "top-up run aborted: " # e.message(), null);
    } finally {
      let stranded = locks.pairs.size();
      for ((owner, canisterId) in locks.pairs.values()) { inFlightRemove(owner, canisterId) };
      if (locks.saga) { groupSwapInFlight := false };
      if (stranded > 0 or locks.saga) {
        log(#warn, #topUp, "released " # stranded.toText() # " in-flight canister flag(s)" # (if (locks.saga) " and the group saga lock" else "") # " left by an aborted top-up run", null);
      };
    };
  };

  // One top-up run. Pass 1 runs direct withdraws and records each
  // non-`#InsufficientFunds` outcome immediately. Pass 2, if any
  // `#InsufficientFunds` entries piled up, runs the group swap and
  // per-participant cycles-ledger retry. Every in-flight flag and the saga
  // lock go through `locks` (see `runTopUps`).
  func runTopUpsLocked(candidates : [(Principal, Principal, Nat)], locks : FiringLocks) : async () {
    if (candidates.size() == 0) return;

    // Snapshot the fee rate once per invocation so a mid-firing settings edit
    // can't charge two different rates to the same batch (decision 1).
    let feeBps = settings.baseServiceFeeBps;
    func computeServiceFee(amount : Nat) : Nat { SwapMath.serviceFee(amount, feeBps) };

    // Snapshot the fee destination once for the whole firing (decision 4):
    // either the primary admin's deposit subaccount (service funding) or the
    // fee pool. Read here so a mid-firing settings edit or balance change
    // can't split one batch across two destinations.
    let feeRouting = await resolveFeeRouting();

    let swapDemand = List.empty<Types.SwapDemand>();
    // Pass-1 shortfalls, staged as (owner, canisterId, amount, needed, balance).
    // Deficits are NOT computed here: a deposit subaccount belongs to the OWNER,
    // so an owner's canisters all draw on one balance and the split can only be
    // decided once pass 1 has finished spending. See the allocation loop below.
    let pendingSwap = List.empty<(Principal, Principal, Nat, Nat, Nat)>();

    // ---- Pass 1: direct withdraws ----
    // Always runs. `attemptDirectTopUp` sets the per-pair `topUpsInFlight`
    // flag before its await; this loop owns the *clear*, which happens
    // AFTER `recordTopUp` so a concurrent `removeCanister` cannot fall
    // between the await's resumption and the history write. The
    // `#insufficientFunds` branch deliberately leaves the flag set —
    // Pass 2 inherits it across the saga and clears it after its own
    // `recordTopUp`. Only Pass 2's saga uses the global `groupSwapInFlight`
    // flag.
    for ((owner, canisterId, amount) in candidates.vals()) {
      // Two fees, deliberately: `serviceFee` is the GROSS charge and is what
      // `applyFeeCharge` must receive — it derives and books the rebate itself,
      // so handing it a pre-netted figure would discount twice. `gatedFee` is
      // the net the owner will actually be asked for, and is what the
      // affordability gate and the pass-2 deficit size against.
      let serviceFee = computeServiceFee(amount);
      let gatedFee = netFeeFor(owner, serviceFee);
      switch (await attemptDirectTopUp(owner, canisterId, amount, gatedFee, locks)) {
        case (#ok blockIndex) {
          // Gate already proved affordability; a failure here is the rare
          // concurrent-withdraw race — record feeError, keep the top-up #ok.
          // `applyFeeCharge` settles loyalty, applies any rebate as a pure
          // discount, charges only the net, and records `net` as the serviceFee.
          let (chargedFee, rebate, feeErr) = await applyFeeCharge(owner, serviceFee, feeRouting.subaccount, feeRouting.toService);
          recordTopUp(owner, canisterId, amount, #ok blockIndex, null, chargedFee, feeErr, rebate);
          inFlightRelease(locks, owner, canisterId);
        };
        case (#fail msg) {
          recordTopUp(owner, canisterId, amount, #err msg, null, 0, null, 0);
          inFlightRelease(locks, owner, canisterId);
        };
        case (#skipped) { /* silent — guard fired; next reading retries */ };
        case (#insufficientFunds { balance }) {
          let needed = SwapMath.directTopUpNeeded(amount, gatedFee, tcyclesLedgerFee());  // withdraw fee + fee-transfer fee
          pendingSwap.add((owner, canisterId, amount, needed, balance));
        };
      };
    };

    // ---- Deficit allocation: one shared pot per owner ----
    // Deposit subaccounts are keyed by owner, so every shortfall of one owner
    // draws on the same balance — an SNS root tracks its whole fleet under a
    // single principal, so this is the normal case, not the edge case. Sizing
    // each candidate's deficit against the full balance independently (the
    // pre-fix behaviour) under-buys the group swap by (k-1)·balance, and the
    // last candidates' retry withdraws then fail with insufficient funds even
    // though the swap "succeeded".
    //
    // The balance is re-read once per owner HERE rather than reused from pass
    // 1: pass 1's own successful withdraws have since spent from the same pot,
    // and the readings it took are stale by exactly that much.
    let pending = pendingSwap.toArray();
    let ownerPot = Map.empty<Principal, Nat>();
    for ((owner, _canisterId, _amount, _needed, _balance) in pending.vals()) {
      switch (ownerPot.get(owner)) {
        case (?_) {};
        case null { ownerPot.add(owner, await tcyclesBalanceOf(owner)) };
      };
    };
    for ((owner, canisterId, amount, needed, balance) in pending.vals()) {
      let pot = switch (ownerPot.get(owner)) { case (?p) p; case null 0 };
      let (deficit, potAfter) = SwapMath.drawFromBalance(needed, pot);
      ownerPot.add(owner, potAfter);
      // The re-read can clear a shortfall pass 1 saw — most often a delivery
      // that was still sitting in the pool's withdraw queue when pass 1 looked.
      // Nothing to buy, and a zero-deficit participant would burn two ICP
      // ledger fees on a staging transfer the pool then rejects, so drop it and
      // let the next sweep's pass 1 take it directly. The pot stays drawn down
      // so the remaining participants size conservatively.
      if (deficit == 0) {
        inFlightRelease(locks, owner, canisterId);
      } else {
        swapDemand.add(
          {
            owner;
            canisterId;
            cycleTopUpAmount = amount;
            deficit;
            tcyclesBalanceBefore = balance;
          }
        );
      };
    };
    if (swapDemand.size() == 0) return;
    let demandArr = swapDemand.toArray();

    // ---- US30 rate gate: swap vs direct mint for the whole batch ----
    // Both rates are flat across the firing, so the batch routes one way as a
    // unit. `target` is the same over-purchased demand `runGroupSwap` quotes for
    // (groupDemand × 1.10 + n · fee). Mint wins iff the same ICP buys more cycles
    // by minting than swapping (`xpe · swapInputIcp > target`). If exactly one
    // rate source is reachable, use it; if neither is, every participant records
    // a rate-unavailable `#err` (no saga runs).
    let groupDemand = SwapMath.sumDeficits(demandArr);
    let target = SwapMath.overPurchaseTarget(groupDemand, demandArr.size(), tcyclesLedgerFee());
    // A throw counts as the swap being unavailable (a pool reply that fails to
    // decode traps inside the quote), so the batch can still mint.
    let swapInput = try { await quoteGroupSwap(target) } catch (e) {
      #err("swap pool quote failed: " # e.message());
    };   // { #ok : Nat; #err : Text }
    let mintRate = await cmcCyclesPerE8s();          // { #ok : Nat; #err : Text }
    let route = SwapMath.chooseRoute(swapInput, mintRate, target);
    // Name a failed rate source: a mint forced by a down pool must not read
    // like a mint chosen on price, nor a swap with no mint fallback behind it
    // like a normal swap.
    let (routeLevel, routeLabel) : (LogLevel, Text) = switch (route, swapInput, mintRate) {
      case (#mint _, #err e, _) { (#warn, "mint (swap unavailable: " # e # ")") };
      case (#mint _, _, _) { (#info, "mint") };
      case (#swap, _, #err e) { (#warn, "swap (mint fallback unavailable: " # e # ")") };
      case (#swap, _, _) { (#info, "swap") };
      case (#none _, _, _) { (#warn, "none (no rate source)") };
    };
    log(routeLevel, #swap, "group saga: " # demandArr.size().toText() # " participant(s), route=" # routeLabel, null);

    // ---- Pass 2: group swap / mint saga ----
    // Concurrent firings during a running saga silently drop the demand
    // accumulated here; the next trigger re-aggregates them. The per-pair
    // flags carried over from Pass 1's `#insufficientFunds` outcomes must be
    // released on this drop, otherwise they leak forever and block both
    // future top-ups and `removeCanister` for those pairs. Also yields to a
    // running LP drain — shared ICP-ledger allowance slot (2026-07-15
    // design, D4); check-and-skip, never wait.
    if (groupSwapInFlight or lpDrainInFlight) {
      for (d in swapDemand.values()) {
        inFlightRelease(locks, d.owner, d.canisterId);
      };
      log(#warn, #swap, "group saga skipped: " # (if (groupSwapInFlight) "another group saga" else "an LP drain") # " is in flight; " # swapDemand.size().toText() # " participant(s) wait for the next check", null);
      return;
    };
    groupSwapInFlight := true;
    locks.saga := true;
    // Swap-route participants the saga handed back and that were then minted
    // for — their funding legs record `source = #mint` (see `sourceOf`).
    var mintFallback : [Types.SwapDemand] = [];
    let resolutions : [Types.ResolutionEntry] = try {
      switch (route) {
        case (#mint xpe) { await runGroupMint(demandArr, xpe) };
        case (#swap) {
          let saga = await runGroupSwap(demandArr);
          if (saga.mintFallback.size() == 0) { saga.resolutions } else {
            // The pool refused these participants before their ICP reached it
            // (paused mid-firing, a deposit trap): mint for them instead.
            let xpe = switch (mintRate) { case (#ok r) { r }; case (#err _) { 0 } };
            if (xpe > 0) {
              log(#warn, #swap, saga.fallbackReason # " — minting for " # saga.mintFallback.size().toText() # " participant(s) instead", null);
              mintFallback := saga.mintFallback;
              saga.resolutions.concat(await runGroupMint(saga.mintFallback, xpe));
            } else {
              let mintErr = switch (mintRate) { case (#err e) { e }; case (#ok _) { "cmc rate zero" } };
              let buf = List.fromArray<Types.ResolutionEntry>(saga.resolutions);
              for (d in saga.mintFallback.vals()) {
                putResolution(
                  buf,
                  d.owner,
                  d.canisterId,
                  {
                    icpContribution = 0;
                    tcyclesDelivered = 0;
                    outcome = #err(saga.fallbackReason # "; mint fallback unavailable: " # mintErr);
                  },
                );
              };
              buf.toArray();
            };
          };
        };
        case (#none msg) {
          // Neither rate source reachable — no saga runs; synthesise a
          // rate-unavailable `#err` for every participant.
          let buf = List.empty<Types.ResolutionEntry>();
          for (d in demandArr.vals()) {
            putResolution(
              buf,
              d.owner,
              d.canisterId,
              {
                icpContribution = 0;
                tcyclesDelivered = 0;
                outcome = #err msg;
              },
            );
          };
          buf.toArray();
        };
      };
    } catch (e) {
      // Saga itself threw — synthesise per-participant exception entries.
      log(#error, #swap, "group saga exception: " # e.message(), null);
      let buf = List.empty<Types.ResolutionEntry>();
      for (d in demandArr.vals()) {
        putResolution(
          buf,
          d.owner,
          d.canisterId,
          {
            icpContribution = 0;
            tcyclesDelivered = 0;
            outcome = #err("saga exception: " # e.message());
          },
        );
      };
      buf.toArray();
    };
    groupSwapInFlight := false;
    locks.saga := false;

    // Funding source per participant: the batch route, except swap-route
    // participants the saga handed to the mint fallback.
    func sourceOf(d : Types.SwapDemand) : { #swap; #mint } {
      switch (route) {
        case (#mint _) { #mint };
        case _ {
          let minted = mintFallback.any(
            func(m : Types.SwapDemand) : Bool {
              Principal.equal(m.owner, d.owner) and Principal.equal(m.canisterId, d.canisterId);
            }
          );
          if (minted) { #mint } else { #swap };
        };
      };
    };

    // ---- Per-participant retry + record ----
    // Every demand pair carries Pass 1's per-pair flag set; the in-flight
    // guard the original retry checked was a self-check that would always
    // skip under the new race-free ordering. Each branch ends with
    // `inFlightRelease` AFTER `recordTopUp` to keep `removeCanister` blocked
    // through the entire write window.
    label retryLoop for (demand in demandArr.vals()) {
      let source = sourceOf(demand);
      let resolution = switch (
        findResolution(resolutions, demand.owner, demand.canisterId)
      ) {
        case (?r) r;
        case null {
          {
            icpContribution = 0;
            tcyclesDelivered = 0;
            outcome = #err("group swap did not resolve participant");
          };
        };
      };
      let originalErr = "insufficient deposited tcycles (balance: "
      # demand.tcyclesBalanceBefore.toText() # ")";
      switch (resolution.outcome) {
        case (#ok) {
          // The saga only proves the pool ACCEPTED the delivery, not that the
          // tokens arrived — `withdrawToSubaccount` returns on enqueue and the
          // pool drains that queue from a timer. Wait for the subaccount to
          // actually cover the withdraw + its net fee before retrying, or the
          // withdraw races the queue and loses (see `awaitTcyclesSettled`).
          let grossFee = computeServiceFee(demand.cycleTopUpAmount);
          let settleTarget = SwapMath.directTopUpNeeded(
            demand.cycleTopUpAmount,
            netFeeFor(demand.owner, grossFee),
            tcyclesLedgerFee(),
          );
          let settled = await awaitTcyclesSettled(demand.owner, settleTarget);
          // Short of even the bare withdraw: the delivery is still in flight, so
          // there is nothing to retry yet and nothing has failed. Record it as
          // deferred — the swap leg and its balance events still land in
          // history — and let the next sweep top up from the settled balance.
          // Between the two bars, the withdraw goes through and only the fee
          // transfer may miss, which is the pre-existing `feeError` outcome.
          if (settled < demand.cycleTopUpAmount + tcyclesLedgerFee()) {
            recordTopUp(
              demand.owner,
              demand.canisterId,
              demand.cycleTopUpAmount,
              #deferred(
                "bought cycles have not settled into the deposit balance yet (balance: "
                # settled.toText() # ", needed: "
                # (demand.cycleTopUpAmount + tcyclesLedgerFee()).toText()
                # ") — the next cycle check will complete this top-up"
              ),
              ?{
                source;
                amountIn = resolution.icpContribution;
                amountOut = resolution.tcyclesDelivered;
                outcome = #ok;
              },
              0,
              null,
              0,
            );
            inFlightRelease(locks, demand.owner, demand.canisterId);
            continue retryLoop;
          };
          let retryOutcome : { #ok : Nat; #err : Text } = try {
            let result = await cyclesLedger.withdraw({
              from_subaccount = ?Subaccount.ofPrincipal(demand.owner);
              to = demand.canisterId;
              amount = demand.cycleTopUpAmount;
              created_at_time = null;
            });
            switch (result) {
              case (#Ok blockIndex) { #ok blockIndex };
              case (#Err err) { #err(Errors.withdraw(err)) };
            };
          } catch (e) {
            #err("cycles ledger unreachable (retry): " # e.message());
          };
          // Charge the fee symmetrically with Pass 1 — only when the retry
          // withdraw itself succeeded (decision 3).
          var chargedFee : Nat = 0;
          var rebateApplied : Nat = 0;
          var feeErr : ?Text = null;
          switch (retryOutcome) {
            case (#ok _) {
              let (net, rebate, err) = await applyFeeCharge(demand.owner, computeServiceFee(demand.cycleTopUpAmount), feeRouting.subaccount, feeRouting.toService);
              chargedFee := net;
              rebateApplied := rebate;
              feeErr := err;
            };
            case (#err _) {};   // retry failed — no fee charged
          };
          recordTopUp(
            demand.owner,
            demand.canisterId,
            demand.cycleTopUpAmount,
            retryOutcome,
            ?{
              source;
              amountIn = resolution.icpContribution;
              amountOut = resolution.tcyclesDelivered;
              outcome = #ok;
            },
            chargedFee,
            feeErr,
            rebateApplied,
          );
          inFlightRelease(locks, demand.owner, demand.canisterId);
        };
        case (#err msg) {
          recordTopUp(
            demand.owner,
            demand.canisterId,
            demand.cycleTopUpAmount,
            // Lead with the actual saga failure; the deposit shortfall that
            // triggered the saga is the de-emphasized tail, not the headline.
            #err(msg # " — " # originalErr),
            ?{
              source;
              amountIn = resolution.icpContribution;
              amountOut = 0;
              outcome = #err msg;
            },
            0,
            null,
            0,
          );
          inFlightRelease(locks, demand.owner, demand.canisterId);
        };
        case (#stuckInPool stuck) {
          recordTopUp(
            demand.owner,
            demand.canisterId,
            demand.cycleTopUpAmount,
            #err(stuckNote(stuck) # " — " # originalErr),
            ?{
              source;
              amountIn = resolution.icpContribution;
              amountOut = resolution.tcyclesDelivered;
              outcome = #stuckInPool stuck;
            },
            0,
            null,
            0,
          );
          inFlightRelease(locks, demand.owner, demand.canisterId);
        };
      };
    };
  };

  // ---------------------------------------------------------------------------
  // LP routing saga (US16, balance-aware since 2026-07-15). Drains the fee
  // pool (backend default TCYCLES account) plus any tracked harvest ICP
  // (pendingHarvestIcp) into the single Unicycle-owned ICPSwap position once
  // the fee pool crosses the admin-tunable threshold. drainIntoLp deposits
  // both legs, swaps half the value delta toward balance, and pairs the lot.
  // Best-effort: failures land in `lpHistory` and never raise to the
  // originating top-up flow.
  // ---------------------------------------------------------------------------

  func recordLpEvent(event : LpEvent) {
    lpHistory := History.prependCapped(lpHistory, event, tunable(MAX_LP_EVENTS));
    switch (event.outcome) {
      case (#ok) { log(#info, #lp, "lp drain: " # event.tcyclesIn.toText() # " tcycles in, " # event.icpOut.toText() # " icp out", null) };
      case (#err msg) { log(#error, #lp, "lp drain failed: " # msg, null) };
    };
  };

  // Step 1: approve + depositFrom the whole fee balance from the backend default
  // account into the pool's unused balance. Two ledger fees (approve + the pool's
  // transfer_from); credited amount = balance - 2 * tcyclesLedgerFee().
  func depositFeesToPool(balance : Nat) : async { #ok : Nat; #err : Text } {
    let depositAmount : Nat = if (balance > 2 * tcyclesLedgerFee()) { balance - 2 * tcyclesLedgerFee() : Nat } else { 0 };
    if (depositAmount == 0) return #err("balance below deposit fees");
    let ledger : ICRC2.Self = actor (Tokens.ledgerCanisterId(#TCYCLES).toText());
    let approveResult = try {
      await ledger.icrc2_approve({
        from_subaccount = null;
        spender = { owner = swapPoolId; subaccount = null };
        amount = depositAmount + tcyclesLedgerFee();
        expected_allowance = null;
        expires_at = null;
        fee = ?tcyclesLedgerFee();
        memo = null;
        created_at_time = null;
      });
    } catch (e) { return #err("tcycles approve unreachable: " # e.message()) };
    switch (approveResult) {
      case (#Err err) { return #err("approve: " # debug_show err) };
      case (#Ok _)    {};
    };
    try {
      switch (await icpSwapPool().depositFrom({ token = Tokens.ledgerCanisterId(#TCYCLES).toText(); amount = depositAmount; fee = tcyclesLedgerFee() })) {
        case (#err e)       { #err(Errors.pool(e, "depositFrom")) };
        case (#ok credited) { #ok credited };
      };
    } catch (e) { #err("pool depositFrom unreachable: " # e.message()) };
  };

  // Step 1b: approve + depositFrom `balance` of tracked harvest ICP from the
  // backend default ICP account into the pool's unused balance. Mirrors
  // depositFeesToPool: two ledger fees; credited = balance - 2 * icpLedgerFee().
  func depositHarvestIcpToPool(balance : Nat) : async { #ok : Nat; #err : Text } {
    let depositAmount : Nat = if (balance > 2 * icpLedgerFee()) { balance - 2 * icpLedgerFee() : Nat } else { 0 };
    if (depositAmount == 0) return #err("balance below deposit fees");
    let ledger : ICRC2.Self = actor (Tokens.ledgerCanisterId(#ICP).toText());
    let approveResult = try {
      await ledger.icrc2_approve({
        from_subaccount = null;
        spender = { owner = swapPoolId; subaccount = null };
        amount = depositAmount + icpLedgerFee();
        expected_allowance = null;
        expires_at = null;
        fee = ?icpLedgerFee();
        memo = null;
        created_at_time = null;
      });
    } catch (e) { return #err("icp approve unreachable: " # e.message()) };
    switch (approveResult) {
      case (#Err err) { return #err("approve: " # debug_show err) };
      case (#Ok _)    {};
    };
    try {
      switch (await icpSwapPool().depositFrom({ token = Tokens.ledgerCanisterId(#ICP).toText(); amount = depositAmount; fee = icpLedgerFee() })) {
        case (#err e)       { #err(Errors.pool(e, "depositFrom")) };
        case (#ok credited) { #ok credited };
      };
    } catch (e) { #err("pool depositFrom unreachable: " # e.message()) };
  };

  // Value `amountIcp` (in-pool) in TCYCLES via a pool quote — sizing input for
  // lpDeltaSwap only. A manipulated quote can skew the ratio but not extract
  // value: the executed swap keeps its FIN-1 slippage floor.
  func quoteIcpValueTc(amountIcp : Nat) : async { #ok : Nat; #err : Text } {
    try {
      switch (await icpSwapPool().quote({ zeroForOne = true; amountIn = amountIcp.toText(); amountOutMinimum = "0" })) {
        case (#ok n)  { #ok n };
        case (#err e) { #err(Errors.pool(e, "quote")) };
      };
    } catch (e) { #err("swap pool unreachable (quote): " # e.message()) };
  };

  // Swap `amount` TCYCLES → ICP. Funds are already credited to the pool from
  // the deposit step; the swap output is credited to the backend's pool ICP
  // balance.
  func swapTcyclesForIcp(amount : Nat) : async { #ok : Nat; #err : Text } {
    // Slippage floor (FIN-1): the CMC peg is a one-way ICP→cycles mint rate, so
    // it overvalues TCYCLES on the sell leg — TCYCLES trades below peg on the
    // pool, and a peg-priced floor rejects even tiny swaps. Quote the pool for
    // this exact trade (like quoteGroupSwap) and require at least
    // (1 - swapSlippageBps) of the quoted ICP out. If the pool is unreachable or
    // quotes zero we can't price the swap, so skip it (best-effort; the next
    // drain retries) rather than swap unprotected.
    let quoted = try {
      await icpSwapPool().quote({ zeroForOne = false; amountIn = amount.toText(); amountOutMinimum = "0" });
    } catch (e) { return #err("swap pool unreachable (quote): " # e.message()) };
    let quotedOut = switch (quoted) {
      case (#err e) { return #err(Errors.pool(e, "quote")) };
      case (#ok 0)  { return #err("quote returned zero output") };
      case (#ok n)  { n };
    };
    let minOut = SwapMath.slippageFloor(quotedOut, settings.swapSlippageBps);
    try {
      switch (await icpSwapPool().swap({ zeroForOne = false; amountIn = amount.toText(); amountOutMinimum = minOut.toText() })) {
        case (#err e) { #err(Errors.pool(e, "swap")) };
        case (#ok n)  { #ok n };
      };
    } catch (e) { #err("pool swap unreachable: " # e.message()) };
  };

  func mintNewPosition(amount0 : Nat, amount1 : Nat) : async { #ok : Nat; #err : Text } {
    try {
      switch (await icpSwapPool().mint({
        token0 = Tokens.ledgerCanisterId(#ICP).toText();
        token1 = Tokens.ledgerCanisterId(#TCYCLES).toText();
        fee = LP_POOL_FEE;
        tickLower = LP_FULL_TICK_LOWER;
        tickUpper = LP_FULL_TICK_UPPER;
        amount0Desired = amount0.toText();
        amount1Desired = amount1.toText();
      })) {
        case (#ok id) { #ok id };
        case (#err e) { #err(Errors.pool(e, "mint")) };
      };
    } catch (e) { #err("pool mint unreachable: " # e.message()) };
  };

  func increaseExistingPosition(id : Nat, amount0 : Nat, amount1 : Nat) : async { #ok : Nat; #err : Text } {
    try {
      switch (await icpSwapPool().increaseLiquidity({ positionId = id; amount0Desired = amount0.toText(); amount1Desired = amount1.toText() })) {
        case (#ok _) { #ok id };
        case (#err e) { #err(Errors.pool(e, "increaseLiquidity")) };
      };
    } catch (e) { #err("pool increaseLiquidity unreachable: " # e.message()) };
  };

  // Pair the full post-swap amounts into the position (mint a new full-range
  // one or increase the existing one) — both already in the pool. The pool
  // consumes the limiting side and auto-refunds the excess side to the
  // backend's default ledger account (see icpswap_pool.did behaviour notes).
  func pairIntoPosition(tcyclesAmount : Nat, icpAmount : Nat) : async { #ok : Nat; #err : Text } {
    switch (lpPositionId) {
      case null   { await mintNewPosition(icpAmount, tcyclesAmount) };
      case (?id)  { await increaseExistingPosition(id, icpAmount, tcyclesAmount) };
    };
  };

  // Unwind a drain whose quote/swap step failed: pull both deposited legs
  // back out of the pool's unused balance. TCYCLES rejoin the fee pool
  // (next drain retries from scratch); ICP returns to the default account
  // and re-enters pendingHarvestIcp with the landed net, so the counter
  // never overstates. A failed withdraw leaves that leg stranded in-pool
  // and untracked — same accepted gap as a failed pair step.
  func recoverDrainDeposits(tc : Nat, icp : Nat, now : Nat, msg : Text) : async LpEvent {
    var detail = msg;
    if (tc > tcyclesLedgerFee()) {
      switch (await withdrawTcyclesToFeePool(tc)) {
        case (#ok _)  {};
        case (#err w) { detail #= "; tc recover failed: " # w };
      };
    };
    if (icp > icpLedgerFee()) {
      switch (await withdrawIcpFromPool(icp)) {
        case (#ok landed) { pendingHarvestIcp += landed };
        case (#err w)     { detail #= "; icp recover failed: " # w };
      };
    };
    { at = now; tcyclesIn = tc; icpOut = 0; positionId = lpPositionId; outcome = #err detail };
  };

  // Shared LP fold saga (US16, balance-aware since 2026-07-15). Deposits
  // `tcAmount` TCYCLES from the fee pool and (best-effort) `icpAmount` of
  // tracked harvest ICP, swaps half the VALUE DELTA so both sides end
  // near-balanced — biased by swapSlippageBps so ICP is the limiting side of
  // the pair step (the pool auto-refunds the excess side to our ledger
  // account; a TCYCLES refund self-recovers via the fee pool, an ICP refund
  // would strand untracked) — then pairs everything into the position.
  // icpAmount == 0 (admin fund) reduces to the previous swap-half behaviour.
  // Caller owns the lpDrainInFlight guard and records the returned event.
  func drainIntoLp(tcAmount : Nat, icpAmount : Nat, now : Nat) : async LpEvent {
    // ---- Step 1: approve + depositFrom the TCYCLES leg ----
    let creditedTc : Nat = switch (await depositFeesToPool(tcAmount)) {
      case (#err msg) { return { at = now; tcyclesIn = 0; icpOut = 0; positionId = lpPositionId; outcome = #err("deposit: " # msg) } };
      case (#ok n) { n };
    };

    // ---- Step 1b: approve + depositFrom the tracked harvest ICP leg ----
    // Best-effort: a failure logs, shaves one fee off the counter (the
    // approve fee may have been spent; the counter must never overstate the
    // live balance) and continues TCYCLES-only — the next drain retries.
    var creditedIcp : Nat = 0;
    if (icpAmount >= tunable(LP_MIN_ICP_DEPOSIT)) {
      switch (await depositHarvestIcpToPool(icpAmount)) {
        case (#ok n) {
          pendingHarvestIcp := if (pendingHarvestIcp > icpAmount) { pendingHarvestIcp - icpAmount : Nat } else { 0 };
          creditedIcp := n;
        };
        case (#err msg) {
          pendingHarvestIcp := if (pendingHarvestIcp > icpLedgerFee()) { pendingHarvestIcp - icpLedgerFee() : Nat } else { 0 };
          log(#error, #lp, "lp drain: icp leg skipped: " # msg, null);
        };
      };
    };

    // ---- Step 2: value the ICP side, size and run the delta swap ----
    let icpValueTc : Nat = if (creditedIcp == 0) { 0 } else {
      switch (await quoteIcpValueTc(creditedIcp)) {
        case (#ok v)    { v };
        case (#err msg) { return await recoverDrainDeposits(creditedTc, creditedIcp, now, "quote: " # msg) };
      };
    };
    var tcInPool = creditedTc;
    var icpInPool = creditedIcp;
    var icpFromSwap : Nat = 0;
    switch (SwapMath.lpDeltaSwap(creditedTc, creditedIcp, icpValueTc, settings.swapSlippageBps, tcyclesLedgerFee(), icpLedgerFee())) {
      case (#none) {};
      case (#tcToIcp amt) {
        switch (await swapTcyclesForIcp(amt)) {
          case (#ok out) {
            tcInPool := creditedTc - amt;
            icpInPool := creditedIcp + out;
            icpFromSwap := out;
          };
          case (#err msg) { return await recoverDrainDeposits(creditedTc, creditedIcp, now, "swap: " # msg) };
        };
      };
      case (#icpToTc amt) {
        switch (await swapIcpForTcycles(amt)) {
          case (#ok out) {
            icpInPool := creditedIcp - amt;
            tcInPool := creditedTc + out;
          };
          case (#err msg) { return await recoverDrainDeposits(creditedTc, creditedIcp, now, "swap: " # msg) };
        };
      };
    };

    // ---- Step 3: pair everything; the pool consumes the limiting side and
    //      auto-refunds the excess (TCYCLES by construction of the bias) ----
    switch (await pairIntoPosition(tcInPool, icpInPool)) {
      case (#err msg) { { at = now; tcyclesIn = creditedTc; icpOut = icpFromSwap; positionId = lpPositionId; outcome = #err("lp pair: " # msg) } };
      case (#ok newPositionId) {
        if (lpPositionId == null) { lpPositionId := ?newPositionId };
        { at = now; tcyclesIn = creditedTc; icpOut = icpFromSwap; positionId = lpPositionId; outcome = #ok };
      };
    };
  };

  func runLpDrain() : async () {
    // Claim the guard synchronously, BEFORE the first await — otherwise two
    // concurrent firings (timer + manual recordCyclesNow) could both pass the
    // check and double-drain the same balance. Also yields to a running group
    // swap: both sagas approve the pool on the ICP ledger from the backend
    // default account, and ICRC-2 allowances are absolute — interleaving
    // would clobber them (2026-07-15 design, D4). Check-and-skip, never
    // wait: the timer retries. Released on the sub-threshold early return
    // and after the saga.
    if (lpDrainInFlight or groupSwapInFlight) return;
    lpDrainInFlight := true;
    let balance = await feePoolBalance();
    if (balance < settings.lpDrainThresholdTcycles) {
      lpDrainInFlight := false;
      return;
    };
    // A paused pool would trap the deposits after we paid their approve fees.
    // Skip silently: an `#err` event every sweep would churn the capped
    // lpHistory (as `runHarvestGated` avoids), and the next sweep retries.
    switch (await swapPoolUsable()) {
      case (#err _) { lpDrainInFlight := false; return };
      case (#ok) {};
    };
    let event = await drainIntoLp(balance, pendingHarvestIcp, Int.abs(Time.now()));
    recordLpEvent(event);
    lpDrainInFlight := false;
  };

  // ---------------------------------------------------------------------------
  // Loyalty harvest saga (US18, reworked 2026-07-15). Claims the LP position's
  // accrued trading fees — the pool auto-withdraws both legs to the backend's
  // default ledger accounts — then credits the reward-per-share accumulator
  // with netTc + the ICP leg valued at the CMC peg. No swap, no withdraw, no
  // admin slice: the TCYCLES leg lands directly in the fee pool, the ICP leg
  // is tracked via pendingHarvestIcp and paired into the LP by the next US16
  // drain. Best-effort like `runLpDrain`: every failure lands a `#err`
  // HarvestEvent and releases the guard, never raising to the top-up flow.
  // ---------------------------------------------------------------------------

  func recordHarvestEvent(event : HarvestEvent) {
    harvestHistory := History.prependCapped(harvestHistory, event, tunable(MAX_HARVEST_EVENTS));
    switch (event.outcome) {
      case (#ok) { log(#info, #harvest, "harvest: " # event.claimedTcycles.toText() # " tcycles claimed (" # event.toAdmin.toText() # " to admin, " # event.toSurplus.toText() # " to surplus)", null) };
      case (#err msg) { log(#error, #harvest, "harvest failed: " # msg, null) };
    };
  };

  // Claim the position's accrued fees. The pool auto-withdraws both legs to
  // the backend's default ledger accounts (net of one ledger fee each, as an
  // enqueued transfer); returned amounts are GROSS. Nothing stays in the
  // pool's unused balance — see icpswap_pool.did's behaviour notes.
  func claimPositionFees(positionId : Nat) : async { #ok : { amount0 : Nat; amount1 : Nat }; #err : Text } {
    try {
      switch (await icpSwapPool().claim({ positionId })) {
        case (#ok amts) { #ok amts };
        case (#err e)   { #err(Errors.pool(e, "claim")) };
      };
    } catch (e) { #err("pool claim unreachable: " # e.message()) };
  };

  // Swap `amountIcp` ICP → TCYCLES in-pool (the drain's #icpToTc delta
  // direction). Funds are already credited to the pool from the deposit step;
  // output is credited to the backend's pool TCYCLES balance.
  func swapIcpForTcycles(amountIcp : Nat) : async { #ok : Nat; #err : Text } {
    // Slippage floor (FIN-1): mirror swapTcyclesForIcp — quote the pool for
    // this exact trade and require at least (1 - swapSlippageBps) of it.
    // Deliberately NOT the CMC peg: pool price and peg carry basis risk in
    // both directions (the old peg-priced floor here floored out every
    // legitimate swap whenever TCYCLES traded above peg, unwinding the drain
    // each sweep and bleeding fees). The drain is portfolio-internal
    // rebalancing — both sides land in the same LP — so the floor's job is
    // only to bound movement between quote and execution, exactly like the
    // TC→ICP leg. If the pool is unreachable or quotes zero we can't price
    // the swap, so skip it (best-effort; the next drain retries).
    let quoted = try {
      await icpSwapPool().quote({ zeroForOne = true; amountIn = amountIcp.toText(); amountOutMinimum = "0" });
    } catch (e) { return #err("swap pool unreachable (quote): " # e.message()) };
    let quotedOut = switch (quoted) {
      case (#err e) { return #err(Errors.pool(e, "quote")) };
      case (#ok 0)  { return #err("quote returned zero output") };
      case (#ok n)  { n };
    };
    let minOut = SwapMath.slippageFloor(quotedOut, settings.swapSlippageBps);
    try {
      switch (await icpSwapPool().swap({ zeroForOne = true; amountIn = amountIcp.toText(); amountOutMinimum = minOut.toText() })) {
        case (#ok n)  { #ok n };
        case (#err e) { #err(Errors.pool(e, "swap")) };
      };
    } catch (e) { #err("pool swap unreachable: " # e.message()) };
  };

  // Withdraw `amount` TCYCLES from the pool's unused balance to the backend's
  // default TCYCLES account (the fee pool). Returns the landed amount (net of
  // the ledger fee the pool's transfer pays).
  func withdrawTcyclesToFeePool(amount : Nat) : async { #ok : Nat; #err : Text } {
    try {
      switch (await icpSwapPool().withdrawToSubaccount({
        token = Tokens.ledgerCanisterId(#TCYCLES).toText();
        fee = tcyclesLedgerFee();
        amount;
        subaccount = Subaccount.DEFAULT;
      })) {
        case (#ok _)  { #ok(if (amount > tcyclesLedgerFee()) { amount - tcyclesLedgerFee() : Nat } else { 0 }) };
        case (#err e) { #err(Errors.pool(e, "withdrawToSubaccount")) };
      };
    } catch (e) { #err("pool withdraw unreachable: " # e.message()) };
  };

  // Withdraw `amount` ICP from the pool's unused balance back to the backend's
  // default ICP account. Mirrors withdrawTcyclesToFeePool; used to un-strand
  // claimed ICP when a floored harvest swap aborts (FIN-1). Returns the landed
  // amount (net of the ICP ledger fee the pool's transfer pays).
  func withdrawIcpFromPool(amount : Nat) : async { #ok : Nat; #err : Text } {
    try {
      switch (await icpSwapPool().withdrawToSubaccount({
        token = Tokens.ledgerCanisterId(#ICP).toText();
        fee = icpLedgerFee();
        amount;
        subaccount = Subaccount.DEFAULT;
      })) {
        case (#ok _)  { #ok(if (amount > icpLedgerFee()) { amount - icpLedgerFee() : Nat } else { 0 }) };
        case (#err e) { #err(Errors.pool(e, "withdrawToSubaccount")) };
      };
    } catch (e) { #err("pool withdraw unreachable: " # e.message()) };
  };

  // Value the position's pending fees against the harvest threshold, consulting
  // the CMC rate only when the TCYCLES leg alone doesn't already clear it and
  // there is ICP owed (US18 review). Callers invoke it only when the threshold is
  // enabled (> 0). #err means the value can't be determined right now (pool or
  // rate unreachable) — the harvest couldn't complete anyway, so callers skip.
  func harvestPendingMeetsThreshold(positionId : Nat) : async { #meets; #below; #err : Text } {
    let income = try {
      switch (await icpSwapPool().refreshIncome(positionId)) {
        case (#ok inc) { inc };
        case (#err e)  { return #err(Errors.pool(e, "refreshIncome")) };
      };
    } catch (e) { return #err("pool refreshIncome unreachable: " # e.message()) };
    switch (SwapMath.harvestThresholdPrecheck(income.tokensOwed1, income.tokensOwed0, settings.harvestThresholdTcycles)) {
      case (#meets) { #meets };
      case (#below) { #below };
      case (#needsRate) {
        let xpe = switch (await cmcCyclesPerE8s()) {
          case (#ok r)  { r };
          case (#err e) { return #err("no rate to value ICP leg: " # e) };
        };
        if (xpe == 0) return #err("no rate to value ICP leg: cmc rate zero");
        let total = income.tokensOwed1 + SwapMath.expectedTcyclesOut(income.tokensOwed0, xpe);
        if (total >= settings.harvestThresholdTcycles) { #meets } else { #below };
      };
    };
  };

  func runHarvest() : async () {
    // Claim the guard synchronously before the first await — mirrors runLpDrain.
    if (harvestInFlight) return;
    harvestInFlight := true;
    let positionId = switch (lpPositionId) {
      case (?id) id;
      case null { harvestInFlight := false; return };
    };
    let now = Int.abs(Time.now());

    // 1. Fetch the CMC rate BEFORE claiming. Valuation is the only fallible
    //    step besides the claim itself, so hoisting it makes the saga
    //    effectively atomic: once the claim lands, nothing else can fail.
    let xpe = switch (await cmcCyclesPerE8s()) {
      case (#ok 0) {
        recordHarvestEvent({ at = now; claimedIcp = 0; claimedTcycles = 0; toAdmin = 0; toSurplus = 0; outcome = #err("no rate to value ICP leg: cmc rate zero") });
        harvestInFlight := false;
        return;
      };
      case (#ok r) { r };
      case (#err e) {
        recordHarvestEvent({ at = now; claimedIcp = 0; claimedTcycles = 0; toAdmin = 0; toSurplus = 0; outcome = #err("no rate to value ICP leg: " # e) });
        harvestInFlight := false;
        return;
      };
    };

    // 2. Claim. The pool AUTO-WITHDRAWS both legs to the backend's default
    //    ledger accounts, net of one ledger fee each: TCYCLES land in the fee
    //    pool (their final destination — US16's drain compounds them), ICP
    //    lands in the default ICP account and is tracked via
    //    pendingHarvestIcp for the next drain to pair into the position.
    let claimed = switch (await claimPositionFees(positionId)) {
      case (#err msg) {
        recordHarvestEvent({ at = now; claimedIcp = 0; claimedTcycles = 0; toAdmin = 0; toSurplus = 0; outcome = #err("claim: " # msg) });
        harvestInFlight := false;
        return;
      };
      case (#ok amts) { amts };
    };
    let netIcp = if (claimed.amount0 > icpLedgerFee()) { claimed.amount0 - icpLedgerFee() : Nat } else { 0 };
    let netTc = if (claimed.amount1 > tcyclesLedgerFee()) { claimed.amount1 - tcyclesLedgerFee() : Nat } else { 0 };
    pendingHarvestIcp += netIcp;

    // 3. Credit: value the ICP leg at the CMC peg instead of swapping it —
    //    manipulation-proof, and it slightly undervalues vs. the pool (the
    //    safe direction: credited surplus never exceeds what the drain
    //    ultimately lands in the LP). No service-funding slice: US17's
    //    per-top-up redirection is the funding path (see 2026-07-15 design).
    let surplus = netTc + SwapMath.expectedTcyclesOut(netIcp, xpe);
    if (surplus > 0 and cumulativeFeesTcycles > 0) {
      accRewardPerShare := Loyalty.advance(accRewardPerShare, surplus, cumulativeFeesTcycles);
      cumulativeSurplusRewardsTcycles += surplus;
    };
    recordHarvestEvent({ at = now; claimedIcp = claimed.amount0; claimedTcycles = surplus; toAdmin = 0; toSurplus = surplus; outcome = #ok });
    harvestInFlight := false;
  };

  // Recurring harvest entry: apply the harvest threshold, then run the saga. A
  // sub-threshold (or unvaluable) cycle skips silently — recording an event every
  // 4h while fees accrue would churn the 30-deep harvestHistory and evict real
  // harvests. `runHarvest` re-reads the position and reclaims the guard itself.
  func runHarvestGated() : async () {
    let positionId = switch (lpPositionId) { case (?id) id; case null { return } };
    // A paused pool would trap the claim: skip silently, for the same reason.
    switch (await swapPoolUsable()) { case (#err _) { return }; case (#ok) {} };
    if (settings.harvestThresholdTcycles > 0) {
      switch (await harvestPendingMeetsThreshold(positionId)) {
        case (#meets) {};
        case (#below) { return };
        case (#err _) { return };
      };
    };
    await runHarvest();
  };

  // Read the live config for one pair (used by both callers below).
  func configFor(owner : Principal, canisterId : Principal) : ?CanisterConfig {
    switch (tracked.get(owner)) {
      case null { null };
      case (?userMap) { userMap.get(canisterId) };
    };
  };

  // The SNS root a tracked entry can be read through, if any: an entry owned by
  // a root contributes that root; a user's entry contributes the stamp
  // `trackedSnsMatch` left on it. null = blackhole-only, no root to fall back to.
  func candidateRootFor(owner : Principal, cfg : CanisterConfig) : ?Principal {
    if (isKnownSnsRoot(owner)) { ?owner } else { cfg.snsRoot };
  };

  // Single-canister blackhole read, flattening "unreachable / trapped" into the
  // same #err shape as a not-a-controller response — every caller treats the two
  // identically and falls through to the other source.
  func blackholeStatus(canisterId : Principal) : async Result.Result<Nat, Text> {
    try {
      switch (await blackhole().canisterStatus(canisterId)) {
        case (#ok status) { #ok(status.cycles) };
        case (#err msg) { #err(msg) };
      };
    } catch (e) { #err("blackhole unreachable: " # e.message()) };
  };

  // Does `root`'s canister summary list `canisterId`? A trapping or unreachable
  // root reads as "no" so callers fall through to the blackhole rather than
  // failing outright.
  func snsSummaryHas(root : Principal, canisterId : Principal) : async Bool {
    switch (await snsRootCycles(root)) {
      case (#ok pairs) { findCycles(pairs, canisterId) != null };
      case (#err _) { false };
    };
  };

  func checkCanister(owner : Principal, canisterId : Principal) : async () {
    // Same rule as runCycleSweep, serially: try the remembered source, fall back
    // to the other when it cannot answer, and flip the memory when the fallback
    // does. One call in the steady state, two across a transition — which is how
    // a canister moving into or out of DAO control keeps being read without a
    // re-registration or a proposal.
    let root = switch (configFor(owner, canisterId)) {
      case (?cfg) { candidateRootFor(owner, cfg) };
      case null { null };
    };
    var cyclesOpt : ?Nat = null;
    var answered : ?Types.ReadSource = null;
    // The error recorded if BOTH sources fail: always the primary's, since that
    // names the source this canister is actually expected to answer from.
    var primaryError : Text = "";

    if (ReadRoute.primaryFor(readSource.get(canisterId), root) == #snsRoot) {
      switch (root) {
        case (?r) {
          switch (await snsRootCycles(r)) {
            case (#ok pairs) {
              switch (findCycles(pairs, canisterId)) {
                case (?c) { cyclesOpt := ?c; answered := ?#snsRoot };
                case null { primaryError := "not found in SNS canisters summary" };
              };
            };
            case (#err msg) { primaryError := msg };
          };
        };
        // Remembered #snsRoot with no association left (the stamp was cleared,
        // or the owner is no longer a known root): only the blackhole is left.
        case null { primaryError := "no SNS root association" };
      };
      if (cyclesOpt == null) {
        switch (await blackholeStatus(canisterId)) {
          case (#ok c) { cyclesOpt := ?c; answered := ?#blackhole };
          case (#err _) {};
        };
      };
    } else {
      switch (await blackholeStatus(canisterId)) {
        case (#ok c) { cyclesOpt := ?c; answered := ?#blackhole };
        case (#err msg) { primaryError := msg };
      };
      if (cyclesOpt == null) {
        switch (root) {
          case (?r) {
            switch (await snsRootCycles(r)) {
              case (#ok pairs) {
                switch (findCycles(pairs, canisterId)) {
                  case (?c) { cyclesOpt := ?c; answered := ?#snsRoot };
                  case null {};
                };
              };
              case (#err _) {};
            };
          };
          case null {};
        };
      };
    };

    switch (cyclesOpt, answered) {
      case (?cycles, ?src) {
        recordReading(canisterId, #ok(cycles));
        readSource.add(canisterId, src);   // flip, or confirm, the memory
      };
      case _ { recordReading(canisterId, #err(primaryError)) };
    };

    switch (configFor(owner, canisterId)) {
      case null {};
      case (?cfg) {
        // Manual checks score exactly like sweeps. Safe to run before the
        // branch below despite mutating `cfg`'s stored twin: readVerdict only
        // ever returns #failure when the read failed, and that is precisely the
        // case where no top-up follows.
        applyStreakVerdict(owner, canisterId, FailureStreak.readVerdict(cfg, cyclesOpt));
        switch (cyclesOpt) {
          case null {};
          case (?cycles) {
            switch (Tracking.classifyForTopUp(cfg, cycles, Int.abs(Time.now()))) {
              case (#remove) { removeTrackedEntry(owner, canisterId) };
              case (#topUp amt) { await runTopUps([(owner, canisterId, amt)]) };
              case (#skip) {};
            };
          };
        };
      };
    };
  };

  // Owners + unique tracked canister counts (shared by adminGetMetrics and the
  // recurring metrics snapshot).
  func trackedCounts() : (Nat, Nat) {
    var ownersCount : Nat = 0;
    let canisters = Set.empty<Principal>();
    for ((_owner, userMap) in tracked.entries()) {
      ownersCount += 1;
      for ((canisterId, _cfg) in userMap.entries()) {
        canisters.add(canisterId);
      };
    };
    (ownersCount, canisters.size());
  };

  // Sample the service-level metrics into the capped snapshot history. Driven
  // by the timer at the end of each firing so consecutive snapshots can be
  // diffed into per-day series (fees collected, top-up volume, growth).
  func recordMetricsSnapshot() : async () {
    let feePool = await feePoolBalance();
    let (ownersCount, trackedCanistersCount) = trackedCounts();
    let snapshot : MetricsSnapshot = {
      at = Int.abs(Time.now());
      ownersCount;
      trackedCanistersCount;
      feePoolBalanceTcycles = feePool;
      serviceCyclesBalance = Cycles.balance();
      cumulativeFeesTcycles;
      cumulativeServiceFundingTcycles;
      cumulativeSurplusRewardsTcycles;
      cumulativeRebatesGrantedTcycles;
      cumulativeTopUpsSucceeded;
      cumulativeTopUpsFailed;
      cumulativeTopUpTcycles;
      accRewardPerShare;
      lpPositionId;
    };
    metricsSnapshots := History.prependCapped(metricsSnapshots, snapshot, tunable(MAX_METRICS_SNAPSHOTS));
  };

  // Timer entry point: the sweep plus bookkeeping that must happen once per
  // firing (completion timestamp, metrics snapshot, start/complete log lines).
  // A throw or trap inside the sweep skips the snapshot + completion line and
  // logs "cycle check aborted"; `finally` still clears the flag, else every
  // later firing would skip until an upgrade.
  func performCycleCheck() : async () {
    if (cycleCheckInFlight) {
      log(#info, #timer, "cycle check still in progress; skipping this firing", null);
      return;
    };
    cycleCheckInFlight := true;
    log(#info, #timer, "cycle check started", null);
    try {
      await runCycleSweep();
      lastCycleCheckAt := ?Int.abs(Time.now());
      await recordMetricsSnapshot();
      log(#info, #timer, "cycle check complete", null);
    } catch (e) {
      log(#error, #timer, "cycle check aborted: " # e.message(), null);
    } finally {
      cycleCheckInFlight := false;
    };
  };

  // One blackhole batch call: fills `resolved` for every id that answered and
  // `failure` for every id that did not. Shared by the sweep's pass 1 and its
  // repair pass so both handle a failed, short, or per-id-erroring response
  // identically. A no-op on an empty id list — the repair pass usually is.
  func readViaBlackhole(
    ids : [Principal],
    resolved : Map.Map<Principal, Nat>,
    failure : Map.Map<Principal, Text>,
  ) : async () {
    if (ids.size() == 0) return;
    let outcome = try {
      #ok(await blackhole().canisterStatuses(ids, settings.batchSize));
    } catch (e) {
      #err("blackhole unreachable: " # e.message());
    };
    switch (outcome) {
      case (#err msg) {
        log(#error, #timer, "cycle check batch failed: " # msg, null);
        for (canisterId in ids.vals()) { failure.add(canisterId, "batch failed: " # msg) };
      };
      case (#ok(#err msg)) {
        log(#error, #timer, "cycle check batch failed: " # msg, null);
        for (canisterId in ids.vals()) { failure.add(canisterId, "batch failed: " # msg) };
      };
      case (#ok(#ok results)) {
        let n = if (results.size() < ids.size()) results.size() else ids.size();
        var i = 0;
        while (i < n) {
          switch (results[i]) {
            case (#ok status) { resolved.add(ids[i], status.cycles) };
            case (#err msg) { failure.add(ids[i], msg) };
          };
          i += 1;
        };
        // Guard against a short response: record an explicit error for any tail
        // id so a partial answer doesn't silently disappear.
        while (i < ids.size()) {
          failure.add(ids[i], "batch length mismatch: no reading returned");
          i += 1;
        };
      };
    };
  };

  func runCycleSweep() : async () {
    // Candidate root per canister: the first non-null found while iterating
    // owners (a root owner contributes itself, a stamped user entry its stamp).
    // Which of two competing roots wins is unspecified and does not matter —
    // either resolves the same canister, and a canister reachable from two
    // roots is pathological. One reading per canister per firing regardless of
    // how many owners track it.
    let rootOf = Map.empty<Principal, Principal>();
    let allIds = Set.empty<Principal>();
    for ((owner, userMap) in tracked.entries()) {
      for ((canisterId, cfg) in userMap.entries()) {
        allIds.add(canisterId);
        if (rootOf.get(canisterId) == null) {
          switch (candidateRootFor(owner, cfg)) {
            case (?r) { rootOf.add(canisterId, r) };
            case null {};
          };
        };
      };
    };
    if (allIds.size() == 0) return;

    // Pass 1 buckets, from the remembered source. With nothing remembered
    // ReadRoute.primaryFor reproduces the pre-`readSource` routing exactly, so
    // this makes precisely the calls the sweep made before: one summary per
    // distinct root, one blackhole batch.
    let snsBucket = Map.empty<Principal, Principal>();   // canisterId -> root
    let bhBucket = List.empty<Principal>();
    for (canisterId in allIds.values()) {
      let root = rootOf.get(canisterId);
      switch (ReadRoute.primaryFor(readSource.get(canisterId), root), root) {
        case (#snsRoot, ?r) { snsBucket.add(canisterId, r) };
        // Remembered #snsRoot but no association left: the blackhole is all
        // that remains to try.
        case (#snsRoot, null) { bhBucket.add(canisterId) };
        case (#blackhole, _) { bhBucket.add(canisterId) };
      };
    };

    let resolved = Map.empty<Principal, Nat>();          // canisterId -> cycles
    let failure = Map.empty<Principal, Text>();          // canisterId -> pass-1 error
    let summaryCache = Map.empty<Principal, [(Principal, Nat)]>();  // root -> pairs

    // --- Pass 1, blackhole bucket. ---
    await readViaBlackhole(bhBucket.toArray(), resolved, failure);

    // --- Pass 1, SNS bucket: one get_sns_canisters_summary per distinct root. ---
    let byRoot = Map.empty<Principal, List.List<Principal>>();
    for ((canisterId, root) in snsBucket.entries()) {
      switch (byRoot.get(root)) {
        case (?l) { l.add(canisterId) };
        case null { let l = List.empty<Principal>(); l.add(canisterId); byRoot.add(root, l) };
      };
    };
    for ((root, ids) in byRoot.entries()) {
      switch (await snsRootCycles(root)) {
        case (#ok pairs) {
          summaryCache.add(root, pairs);
          for (canisterId in ids.values()) {
            switch (findCycles(pairs, canisterId)) {
              case (?cycles) { resolved.add(canisterId, cycles) };
              case null { failure.add(canisterId, "not found in SNS canisters summary") };
            };
          };
        };
        case (#err msg) {
          log(#error, #timer, "sns root summary failed for " # root.toText() # ": " # msg, null);
          for (canisterId in ids.values()) { failure.add(canisterId, "sns root summary failed: " # msg) };
        };
      };
    };

    // --- Pass 2: repair what pass 1 could not read, and flip the remembered
    // source when the other one answers. This is what makes a canister moving
    // into or out of DAO control keep working with no proposal and no
    // re-registration. A root-level failure falls through as well as a
    // per-canister miss, so a blackhole-mode entry does not break whenever its
    // root has a bad minute. In the steady state both lists are empty and this
    // costs nothing. ---
    let repairViaBlackhole = List.empty<Principal>();
    let repairViaRoot = List.empty<(Principal, Principal)>();
    for ((canisterId, _msg) in failure.entries()) {
      if (snsBucket.get(canisterId) != null) {
        repairViaBlackhole.add(canisterId);
      } else {
        switch (rootOf.get(canisterId)) {
          case (?r) { repairViaRoot.add((canisterId, r)) };
          case null {};   // blackhole-only with no root to try: nothing to repair
        };
      };
    };

    if (repairViaBlackhole.size() > 0) {
      let repaired = Map.empty<Principal, Nat>();
      // Repair failures are discarded: the reading keeps pass 1's error, which
      // names the source the canister is expected to answer from. `readSource`
      // is left alone too, so a genuinely dead canister does not thrash its mode.
      let discarded = Map.empty<Principal, Text>();
      await readViaBlackhole(repairViaBlackhole.toArray(), repaired, discarded);
      for ((canisterId, cycles) in repaired.entries()) {
        resolved.add(canisterId, cycles);
        ignore failure.delete(canisterId);
        readSource.add(canisterId, #blackhole);
      };
    };

    for ((canisterId, root) in repairViaRoot.values()) {
      // Free when pass 1 already fetched this root's summary.
      let pairs = switch (summaryCache.get(root)) {
        case (?p) { ?p };
        case null {
          switch (await snsRootCycles(root)) {
            case (#ok p) { summaryCache.add(root, p); ?p };
            case (#err _) { null };
          };
        };
      };
      switch (pairs) {
        case (?p) {
          switch (findCycles(p, canisterId)) {
            case (?cycles) {
              resolved.add(canisterId, cycles);
              ignore failure.delete(canisterId);
              readSource.add(canisterId, #snsRoot);
            };
            case null {};
          };
        };
        case null {};
      };
    };

    // One reading per canister, recorded after every read has settled.
    for ((canisterId, cycles) in resolved.entries()) { recordReading(canisterId, #ok(cycles)) };
    for ((canisterId, msg) in failure.entries()) { recordReading(canisterId, #err(msg)) };
    let readingByCanister = resolved;

    // Snapshot below-threshold (owner, canisterId, cycleTopUpAmount) candidates
    // and expired-suspension removals from `tracked` AFTER all the read awaits.
    // Iterating the mutable `tracked` map is only safe between awaits, so build
    // the snapshot here (no await inside the loop) and run the saga after. Reads
    // the live config so any edits up to this point win.
    let candidates = List.empty<(Principal, Principal, Nat)>();
    let toRemove = List.empty<(Principal, Principal)>();
    // Staged rather than applied inline: `applyStreakVerdict` can suspend an
    // entry, which writes into the very `tracked` map this loop is iterating.
    let readVerdicts = List.empty<(Principal, Principal, FailureStreak.Verdict)>();
    for ((owner, userMap) in tracked.entries()) {
      for ((canisterId, cfg) in userMap.entries()) {
        readVerdicts.add((owner, canisterId, FailureStreak.readVerdict(cfg, readingByCanister.get(canisterId))));
        switch (readingByCanister.get(canisterId)) {
          case (?cycles) {
            switch (Tracking.classifyForTopUp(cfg, cycles, Int.abs(Time.now()))) {
              case (#remove) { toRemove.add((owner, canisterId)) };
              case (#topUp amt) { candidates.add((owner, canisterId, amt)) };
              case (#skip) {};
            };
          };
          case null {};
        };
      };
    };
    // Read verdicts first: an entry whose suspension just expired scores
    // #neutral, so the removal below still wins for it either way.
    for ((owner, canisterId, v) in readVerdicts.values()) {
      applyStreakVerdict(owner, canisterId, v);
    };
    for ((owner, canisterId) in toRemove.values()) {
      removeTrackedEntry(owner, canisterId);
    };
    await runTopUps(candidates.toArray());
    await runHarvestGated();
    await runLpDrain();
    await runSnsDepositChecks();
    await runSnsReportChecks();
    await runSnsDrainAlertChecks();
  };

  public shared query ({ caller }) func whoami() : async Principal {
    caller;
  };

  public query func getBlackholeCanister() : async Principal {
    blackholeId;
  };

  public query func getIcpSwapPool() : async Principal {
    swapPoolId;
  };

  public query func getCmcCanister() : async Principal {
    cmcCanisterId;
  };

  public query func getSnsWasmCanister() : async Principal {
    snsWasmCanisterId;
  };

  // Owner-facing view of the cycle-check timer (todo-18): the last completed
  // sweep timestamp + the configured interval. Global (the sweep covers the
  // whole fleet in one firing), so it takes no caller and needs no SNS twin;
  // the client estimates the next check as lastCycleCheckAt + interval.
  public query func getTimerSchedule() : async TimerSchedule {
    {
      lastCycleCheckAt;
      cycleCheckIntervalSeconds = settings.cycleCheckIntervalSeconds;
      maxConsecutiveTopUpFailures = tunable(MAX_CONSECUTIVE_TOPUP_FAILURES);
    };
  };

  public query func getDepositAccount(owner : Principal) : async ICRC2.Account {
    {
      owner = Principal.fromActor(self);
      subaccount = ?Subaccount.ofPrincipal(owner);
    };
  };

  // The fee pool is the backend's own default TCYCLES account (US16). Exposed
  // so the frontend / CLI can read or audit it directly.
  public query func getFeePoolAccount() : async ICRC2.Account {
    { owner = Principal.fromActor(self); subaccount = null };
  };

  // The caller's own loyalty status (US18). A `query`, so it computes pending
  // reward without mutating. Anonymous callers reflect a zeroed account.
  public shared query ({ caller }) func getMyLoyaltyStatus() : async MyLoyaltyStatus {
    let a = accountOf(caller);
    let pending = Loyalty.pendingReward(a, accRewardPerShare);
    { feeContributedTcycles = a.shares; claimableRebateTcycles = a.accrued + pending };
  };

  public shared ({ caller }) func deposit(
    token : Token,
    amount : Nat,
  ) : async Result.Result<Nat, DepositError> {
    await depositFor(caller, token, amount);
  };

  func depositFor(
    caller : Principal,
    token : Token,
    amount : Nat,
  ) : async Result.Result<Nat, DepositError> {
    if (caller.isAnonymous()) {
      return #err(#anonymous);
    };
    if (amount == 0) {
      return #err(#zeroAmount);
    };

    let ledger : ICRC2.Self = actor (Tokens.ledgerCanisterId(token).toText());

    let result = await ledger.icrc2_transfer_from({
      spender_subaccount = null;
      from = { owner = caller; subaccount = null };
      to = {
        owner = Principal.fromActor(self);
        subaccount = ?Subaccount.ofPrincipal(caller);
      };
      amount;
      fee = null;
      memo = null;
      created_at_time = null;
    });

    switch (result) {
      case (#Ok blockIndex) {
        // The transfer_from fee comes out of the sender's main account, so the
        // subaccount credit is exactly `amount`.
        recordBalanceEvent(caller, token, amount, #credit, #deposit);
        #ok blockIndex;
      };
      case (#Err err) { #err(#transferFrom err) };
    };
  };

  public shared ({ caller }) func withdraw(
    token : Token,
    amount : Nat,
  ) : async Result.Result<Nat, WithdrawError> {
    await withdrawFor(caller, token, amount);
  };

  func withdrawFor(
    caller : Principal,
    token : Token,
    amount : Nat,
  ) : async Result.Result<Nat, WithdrawError> {
    await doWithdrawTransfer(caller, { owner = caller; subaccount = null }, caller, token, amount);
  };

  // Shared withdraw mechanics: move `amount` of `token` out of the
  // `ofPrincipal(fromKey)` deposit subaccount to `to`, booking the debit under
  // `recordKey`. Callers needing a destination other than the source owner
  // (SNS withdraws → treasury / configured account) pass them separately.
  func doWithdrawTransfer(
    fromKey : Principal,
    to : ICRC1.Account,
    recordKey : Principal,
    token : Token,
    amount : Nat,
  ) : async Result.Result<Nat, WithdrawError> {
    if (fromKey.isAnonymous()) {
      return #err(#anonymous);
    };
    if (amount == 0) {
      return #err(#zeroAmount);
    };

    let ledger : ICRC1.Self = actor (Tokens.ledgerCanisterId(token).toText());

    let result = await ledger.icrc1_transfer({
      from_subaccount = ?Subaccount.ofPrincipal(fromKey);
      to;
      amount;
      fee = null;
      memo = null;
      created_at_time = null;
    });

    switch (result) {
      case (#Ok blockIndex) {
        // `fee = null` → the ledger's default fee is debited from the sending
        // subaccount on top of `amount`.
        let ledgerFee = switch (token) {
          case (#ICP) { icpLedgerFee() };
          case (#TCYCLES) { tcyclesLedgerFee() };
        };
        recordBalanceEvent(recordKey, token, amount + ledgerFee, #debit, #withdraw);
        #ok blockIndex;
      };
      case (#Err err) { #err(#transfer err) };
    };
  };

  public shared query ({ caller }) func getTrackedCanisters() : async [TrackedCanister] {
    switch (tracked.get(caller)) {
      case null { [] };
      case (?userMap) {
        userMap.entries().map(
          func((id, cfg)) { { canisterId = id; config = cfg } }
        ).toArray();
      };
    };
  };

  public shared query ({ caller }) func getCanisterHistory(
    canisterId : Principal
  ) : async ?CanisterHistory {
    switch (tracked.get(caller)) {
      case null { null };
      case (?userMap) {
        switch (userMap.get(canisterId)) {
          case null { null };
          case (?cfg) {
            ?{
              canisterId;
              config = cfg;
              readings = readingsFor(canisterId);
              topUps = topUpsFor(caller, canisterId);
              consecutiveFailures = streakFor(caller, canisterId);
            };
          };
        };
      };
    };
  };

  // Whole-fleet batch of the per-canister CanisterHistory that
  // getCanisterHistory returns one-at-a-time, so the Overview can fetch current
  // cycles + reading series + top-up activity for every tracked canister in a
  // single query instead of one call per canister (todo-4). Per-canister payload
  // is bounded by settings.maxReadingsPerCanister / maxTopUpsPerCanister (~11 KB
  // fully saturated), so the aggregate stays under the ~2 MB query-response limit
  // up to ~150 tracked canisters; revisit with pagination if a fleet nears that.
  func fleetSummaryFor(owner : Principal) : [CanisterHistory] {
    switch (tracked.get(owner)) {
      case null { [] };
      case (?userMap) {
        userMap.entries().map(
          func((id, cfg)) {
            {
              canisterId = id;
              config = cfg;
              readings = readingsFor(id);
              topUps = topUpsFor(owner, id);
              consecutiveFailures = streakFor(owner, id);
            }
          }
        ).toArray();
      };
    };
  };

  public shared query ({ caller }) func getFleetSummary() : async [CanisterHistory] {
    fleetSummaryFor(caller);
  };

  public shared ({ caller }) func upsertCanister(
    canisterId : Principal,
    config : CanisterConfig,
  ) : async Result.Result<(), UpsertCanisterError> {
    await upsertCanisterFor(caller, canisterId, config, #user);
  };

  // Apply many canisters' desired tracking state in one call. The point is the
  // probes: upsertCanisterFor pays 1-2 outbound calls PER canister, and those
  // are redundant across a batch — one SNS canisters summary answers every
  // canister under that root, and the blackhole already exposes a batched
  // canisterStatuses. setCanisterSuspendedFor and removeCanisterFor are
  // synchronous, so the probes are the only awaits in the whole operation:
  // two outbound calls on the SNS path, and on the plain-user path one plus at
  // most one list_sns_canisters per tracked root for ids the blackhole could
  // not answer (bounded per USER by maxTrackedSnsPerUser, not per entry).
  public shared ({ caller }) func batchTrackCanisters(
    entries : [BatchTrackEntry]
  ) : async Result.Result<[BatchTrackEntryResult], BatchTrackError> {
    await batchTrackCanistersFor(caller, entries, #user);
  };

  public shared ({ caller }) func asSnsBatchTrackCanisters(
    root : Principal,
    entries : [BatchTrackEntry],
  ) : async Result.Result<[BatchTrackEntryResult], BatchTrackError> {
    requireSnsAdmin(caller, root, "asSnsBatchTrackCanisters");
    await batchTrackCanistersFor(root, entries, #snsAdmin);
  };

  func batchTrackCanistersFor(
    owner : Principal,
    entries : [BatchTrackEntry],
    origin : ReadRoute.UpsertOrigin,
  ) : async Result.Result<[BatchTrackEntryResult], BatchTrackError> {
    if (owner.isAnonymous()) return #err(#anonymous);
    // An empty batch does nothing, so it costs nothing.
    if (entries.size() == 0) return #ok([]);
    // Size FIRST: findDuplicate's scan is quadratic.
    if (entries.size() > BatchTrack.MAX_ENTRIES) {
      return #err(#tooManyEntries { max = BatchTrack.MAX_ENTRIES; got = entries.size() });
    };
    switch (BatchTrack.findDuplicate(entries)) {
      case (?canisterId) { return #err(#duplicateEntry { canisterId }) };
      case null {};
    };
    if (not consumeGlobalTokens(BATCH_TOKEN_COST)) return #err(#rateLimited);

    // Pre-probe verdicts. Everything decidable without an outbound call is
    // decided here, so the probe set carries only entries that can still land.
    let ownerMap = tracked.get(owner);
    let isTracked = func(id : Principal) : Bool {
      switch (ownerMap) { case null { false }; case (?m) { m.get(id) != null } };
    };
    let caps : BatchTrack.Caps = {
      ownerIsNew = (switch (ownerMap) { case null { true }; case (?_) { false } });
      ownerCount = tracked.size();
      maxOwners = settings.maxOwners;
      trackedCount = (switch (ownerMap) { case null { 0 }; case (?m) { m.size() } });
      maxCanistersPerOwner = settings.maxCanistersPerOwner;
    };
    let verdicts = BatchTrack.precheck(entries, isTracked, caps);
    let toProbe = BatchTrack.probeIds(entries, verdicts);

    // ---- The only awaits in this function. ----
    let inSummary = Set.empty<Principal>(); // the SNS canisters summary lists it
    let readable = Set.empty<Principal>(); // the blackhole answered for it
    let unreadable = Map.empty<Principal, Text>(); // ...or said why it could not
    let stampRoot = Map.empty<Principal, Principal>(); // user path: matched root
    let ownerIsRoot = isKnownSnsRoot(owner);

    // Nothing to verify (an all-untrack batch, or every track already rejected)
    // means nothing to probe: skip both outbound calls entirely. The SNS
    // summary in particular fans `canister_status` out across the whole DAO.
    if (toProbe.size() == 0) {} else if (ownerIsRoot) {
      // ONE summary for the whole batch: snsSummaryHas refetches it per id.
      switch (await snsRootCycles(owner)) {
        case (#ok pairs) { for ((id, _) in pairs.vals()) { inSummary.add(id) } };
        case (#err _) {};
      };
      let need = List.empty<Principal>();
      for (id in toProbe.vals()) { if (not inSummary.contains(id)) { need.add(id) } };
      await probeBlackholeBatch(need.toArray(), readable, unreadable);
    } else {
      await probeBlackholeBatch(toProbe, readable, unreadable);
      // Ids the blackhole could not answer fall back to the owner's tracked SNS
      // roots. trackedSnsMatch refetches every root's listing per canister; here
      // each listing is fetched ONCE and matched against every unresolved id.
      let unresolved = List.empty<Principal>();
      for (id in toProbe.vals()) { if (not readable.contains(id)) { unresolved.add(id) } };
      if (unresolved.size() > 0) {
        let roots = switch (userTrackedSnsRoots.get(owner)) {
          case null { [] };
          case (?s) { s.values().toArray() };
        };
        label roots for (root in roots.vals()) {
          // Every id already matched: stop paying for listings we cannot use.
          // maxTrackedSnsPerUser is admin-tunable well above its default, so
          // this bound matters.
          if (stampRoot.size() == unresolved.size()) break roots;
          let listing = try { ?(await snsRoot(root).list_sns_canisters({})) } catch (_) { null };
          switch (listing) {
            case (?res) {
              for (id in unresolved.values()) {
                if (stampRoot.get(id) == null and SnsCanisters.contains(res, id)) {
                  stampRoot.add(id, root);
                };
              };
            };
            case null {};
          };
        };
      };
    };

    // ---- Apply. No awaits past this point. ----
    // Untracks run FIRST, ahead of every track, so that swapping one canister
    // for another at the per-owner cap succeeds whichever order the two entries
    // arrive in — the same reason BatchTrack.precheck credits them up front.
    // Results are collected in input order and replayed into `out` below.
    let untrackDone = List.empty<BatchTrackEntryResult>();
    var u = 0;
    while (u < entries.size()) {
      switch (verdicts[u], entries[u].intent) {
        case (null, #untrack) {
          untrackDone.add(
            switch (removeCanisterFor(owner, entries[u].canisterId)) {
              case (#ok) { #ok };
              // Already untracked: the desired end state is satisfied.
              case (#err(#notTracked)) { #ok };
              case (#err other) { #untrackErr(other) };
            }
          );
        };
        case _ {};
      };
      u += 1;
    };
    let untrackResults = untrackDone.toArray();

    let out = List.empty<BatchTrackEntryResult>();
    var nextUntrack = 0;
    var i = 0;
    while (i < entries.size()) {
      let e = entries[i];
      let id = e.canisterId;
      switch (verdicts[i]) {
        case (?err) { out.add(#upsertErr(err)) };
        case null {
          switch (e.intent) {
            case (#untrack) {
              // Applied in the pass above; both passes visit untracks in input
              // order, so this counter stays aligned.
              out.add(untrackResults[nextUntrack]);
              nextUntrack += 1;
            };
            case (#track t) {
              // Re-read `tracked` after the probes: it can move while they are
              // in flight, so precheck's cap is only a gate. Same pre-gate /
              // post-await-recheck split as upsertCanisterFor.
              let liveMap = tracked.get(owner);
              let alreadyTracked = switch (liveMap) {
                case null { false };
                case (?m) { m.get(id) != null };
              };
              let liveCount = switch (liveMap) { case null { 0 }; case (?m) { m.size() } };
              if (not alreadyTracked and liveCount >= settings.maxCanistersPerOwner) {
                out.add(#upsertErr(#canisterLimitReached { maxCanistersPerOwner = settings.maxCanistersPerOwner }));
              } else {
                // Verification. An SNS-owned entry goes through ReadRoute.gate;
                // a plain user keeps its own blackhole -> tracked-SNS ladder
                // (ReadRoute.gate is documented as never seeing `#user`).
                let decision : Result.Result<(Types.ReadSource, ?Principal), UpsertCanisterError> = if (ownerIsRoot) {
                  let seen = inSummary.contains(id);
                  // blackholeOk is "in the summary, or the probe answered" — the
                  // derivation ReadRoute.gate's inputs assume.
                  let bhOk = seen or readable.contains(id);
                  switch (ReadRoute.gate(origin, alreadyTracked, seen, bhOk)) {
                    case (#allow src) { #ok((src, null)) };
                    case (#requiresProposal) { #err(#requiresProposal { canisterId = id }) };
                    case (#unverifiable) {
                      #err(
                        #snsRootNotController {
                          snsRootCanisterId = owner;
                          blackholeCanisterId = blackholeId;
                          reason = "not in the SNS canisters summary, and the blackhole is not a controller";
                        }
                      );
                    };
                  };
                } else if (readable.contains(id)) {
                  #ok((#blackhole, null));
                } else {
                  switch (stampRoot.get(id)) {
                    case (?root) { #ok((#snsRoot, ?root)) };
                    case null {
                      let reason = switch (unreadable.get(id)) {
                        case (?r) { r };
                        case null { "blackhole did not answer" };
                      };
                      #err(#blackholeNotController { blackholeCanisterId = blackholeId; reason });
                    };
                  };
                };
                switch (decision) {
                  case (#err err) { out.add(#upsertErr(err)) };
                  case (#ok(verifiedSource, verifiedSnsRoot)) {
                    let userMap = switch (tracked.get(owner)) {
                      case (?m) m;
                      case null {
                        let fresh = Map.empty<Principal, CanisterConfig>();
                        tracked.add(owner, fresh);
                        fresh;
                      };
                    };
                    let prior = userMap.get(id);
                    let merged = Tracking.mergeConfig(prior, t.config);
                    let stored = { merged with snsRoot = verifiedSnsRoot };
                    userMap.add(id, stored);
                    readSource.add(id, verifiedSource);
                    log(#info, #topUp, "batchTrackCanisters " # id.toText() # " " # debug_show prior # " -> " # debug_show stored, ?owner);
                    // Suspension has its own writer (mergeConfig preserves the
                    // prior value), so reconcile it only when it differs.
                    let isSuspended = stored.suspendedUntil != null;
                    if (t.suspended != isSuspended) {
                      switch (setCanisterSuspendedFor(owner, id, t.suspended)) {
                        case (#ok) { out.add(#ok) };
                        case (#err se) { out.add(#suspendErr(se)) };
                      };
                    } else { out.add(#ok) };
                  };
                };
              };
            };
          };
        };
      };
      i += 1;
    };
    #ok(out.toArray());
  };

  // One batched blackhole read for the whole batch: records every id that
  // answered in `readable` and the reason for every id that did not in
  // `unreadable`. Mirrors readViaBlackhole's handling of a failed, short, or
  // per-id-erroring response. A no-op on an empty id list.
  func probeBlackholeBatch(
    ids : [Principal],
    readable : Set.Set<Principal>,
    unreadable : Map.Map<Principal, Text>,
  ) : async () {
    if (ids.size() == 0) return;
    let outcome = try {
      #ok(await blackhole().canisterStatuses(ids, settings.batchSize));
    } catch (e) {
      #err("blackhole unreachable: " # e.message());
    };
    switch (outcome) {
      case (#err msg) { for (id in ids.vals()) { unreadable.add(id, msg) } };
      case (#ok(#err msg)) { for (id in ids.vals()) { unreadable.add(id, msg) } };
      case (#ok(#ok results)) {
        var i = 0;
        while (i < ids.size()) {
          if (i < results.size()) {
            switch (results[i]) {
              case (#ok _) { readable.add(ids[i]) };
              case (#err msg) { unreadable.add(ids[i], msg) };
            };
          } else {
            // A short response is the blackhole's problem, not the caller's.
            unreadable.add(ids[i], "blackhole returned no status for this canister");
          };
          i += 1;
        };
      };
    };
  };

  // Keep the blackhole controllership precondition isolated in this one helper:
  // US23 branches here (blackhole vs. SNS-root controllership) without touching
  // either the public method or the SNS twin. `enforceGlobalLimit` is true for
  // the user-facing method; the SNS twin passes false (a passed proposal must
  // execute, never be throttled).
  func upsertCanisterFor(
    caller : Principal,
    canisterId : Principal,
    config : CanisterConfig,
    origin : ReadRoute.UpsertOrigin,
  ) : async Result.Result<(), UpsertCanisterError> {
    if (caller.isAnonymous()) return #err(#anonymous);
    if (config.minCycleBalance == 0) return #err(#zeroMinCycleBalance);
    if (config.cycleTopUpAmount == 0) return #err(#zeroCycleTopUpAmount);

    // Growth caps (DOS-1): bound distinct owner principals and per-owner
    // canisters so principal-rotation cannot grow `tracked` toward an
    // unrecoverable heap brick. Checked BEFORE the global token and the paid
    // blackhole probe so a capped-out registry costs nothing. Only *growth* is
    // capped: re-upserting an already-tracked pair is an in-place update and
    // always passes. (This is a pre-probe gate; the authoritative add below
    // re-reads `tracked` after the probe's commit point.)
    switch (tracked.get(caller)) {
      case null {
        if (tracked.size() >= settings.maxOwners) {
          return #err(#ownerLimitReached { maxOwners = settings.maxOwners });
        };
      };
      case (?userMap) {
        switch (userMap.get(canisterId)) {
          case null {
            if (userMap.size() >= settings.maxCanistersPerOwner) {
              return #err(#canisterLimitReached { maxCanistersPerOwner = settings.maxCanistersPerOwner });
            };
          };
          case (?_) {};
        };
      };
    };

    // Global rate limit (DOS-2): user and admin paths only. A passed proposal
    // must execute, never be throttled. After the caps so a rejected call
    // spends no token; before the probe so the bucket bounds the backend-paid
    // outbound rate.
    if (origin != #snsProposal and not consumeGlobalToken()) return #err(#rateLimited);

    // Verification. An SNS-owned entry (caller is a known SNS root) is confirmed
    // via the root's canister summary, or — new — via the blackhole when the
    // canister sits outside the DAO's control set; ReadRoute.gate decides
    // whether that second case may be REGISTERED, which only governance may do.
    // A plain user is confirmed via the blackhole probe, falling back to
    // membership in one of the caller's tracked SNSes. `verifiedSnsRoot` still
    // stamps only the user fallback; `verifiedSource` seeds `readSource` so the
    // first sweep after registration reads through the right source.
    var verifiedSnsRoot : ?Principal = null;
    var verifiedSource : Types.ReadSource = #blackhole;
    if (isKnownSnsRoot(caller)) {
      let alreadyTracked = switch (tracked.get(caller)) {
        case null { false };
        case (?m) { m.get(canisterId) != null };
      };
      // Probe order. A NEW registration must consult the summary first: the gate
      // turns on DAO control, and a `readSource` entry could have been seeded by
      // a different owner tracking the same canister. For an entry this root
      // already tracks the gate allows either source, so start with the
      // remembered one and skip the second probe when it answers.
      let snsFirst =
        not alreadyTracked
        or ReadRoute.primaryFor(readSource.get(canisterId), ?caller) == #snsRoot;
      var inSummary = false;
      var blackholeOk = false;
      if (snsFirst) {
        inSummary := await snsSummaryHas(caller, canisterId);
        if (not inSummary) {
          blackholeOk := Result.isOk(await blackholeStatus(canisterId));
        } else { blackholeOk := true };
      } else {
        blackholeOk := Result.isOk(await blackholeStatus(canisterId));
        if (not blackholeOk) { inSummary := await snsSummaryHas(caller, canisterId) };
      };
      switch (ReadRoute.gate(origin, alreadyTracked, inSummary, blackholeOk)) {
        case (#allow src) { verifiedSource := src };
        case (#requiresProposal) { return #err(#requiresProposal { canisterId }) };
        case (#unverifiable) {
          return #err(#snsRootNotController {
            snsRootCanisterId = caller;
            blackholeCanisterId = blackholeId;
            reason = "not in the SNS canisters summary, and the blackhole is not a controller";
          });
        };
      };
    } else {
      switch (await blackholeStatus(canisterId)) {
        case (#ok _) { verifiedSource := #blackhole };
        case (#err reason) {
          switch (await trackedSnsMatch(caller, canisterId)) {
            case (?root) { verifiedSnsRoot := ?root; verifiedSource := #snsRoot };
            case null {
              return #err(#blackholeNotController { blackholeCanisterId = blackholeId; reason });
            };
          };
        };
      };
    };

    let userMap = switch (tracked.get(caller)) {
      case (?m) m;
      case null {
        let fresh = Map.empty<Principal, CanisterConfig>();
        tracked.add(caller, fresh);
        fresh;
      };
    };
    let prior = userMap.get(canisterId);
    let merged = Tracking.mergeConfig(prior, config);
    let stored = { merged with snsRoot = verifiedSnsRoot };
    userMap.add(canisterId, stored);
    // Seed the remembered source from whichever check just passed, so a new
    // entry never pays a repair pass on its first sweep.
    readSource.add(canisterId, verifiedSource);
    // Audit the tracking-config change. Without this, a later threshold raise is
    // indistinguishable in the cycle history from a missed top-up: an old reading
    // that was fine under the threshold then in effect looks below-threshold once
    // the higher line is drawn over it. The prior->new diff lets the threshold (and
    // top-up amount) in effect at any time be reconstructed. Mirrors
    // updateAdminSettings' diff style; covers the direct + both SNS upsert paths,
    // which all funnel through here.
    log(#info, #topUp, "upsertCanister " # canisterId.toText() # " " # debug_show prior # " -> " # debug_show stored, ?caller);
    #ok();
  };

  public shared ({ caller }) func setCanisterSuspended(
    canisterId : Principal,
    suspend : Bool,
  ) : async Result.Result<(), SuspendCanisterError> {
    setCanisterSuspendedFor(caller, canisterId, suspend);
  };

  func setCanisterSuspendedFor(
    caller : Principal,
    canisterId : Principal,
    suspend : Bool,
  ) : Result.Result<(), SuspendCanisterError> {
    if (caller.isAnonymous()) return #err(#anonymous);
    let userMap = switch (tracked.get(caller)) {
      case null { return #err(#notTracked) };
      case (?m) m;
    };
    let cfg = switch (userMap.get(canisterId)) {
      case null { return #err(#notTracked) };
      case (?c) c;
    };
    // `true` always overwrites with a fresh `now + 60d` — this is also the
    // Extend affordance (re-calling with `true` resets the deadline). `false`
    // clears the field. Idempotent: re-calling with the same value is a
    // no-op as far as visible behaviour goes.
    // Lifting a suspension clears the streak. Without this an un-suspended
    // entry sits at the threshold and re-suspends on its very next failure —
    // one sweep of grace instead of five. The SNS twin (`asSnsSetSuspended`)
    // and the batch path both delegate here, so this covers all three.
    if (not suspend) { clearStreak(caller, canisterId) };
    let nextSuspendedUntil : ?Nat = if (suspend) {
      ?(Settings.suspendDeadline(Int.abs(Time.now())));
    } else { null };
    userMap.add(canisterId, {
      minCycleBalance = cfg.minCycleBalance;
      cycleTopUpAmount = cfg.cycleTopUpAmount;
      suspendedUntil = nextSuspendedUntil;
      nickname = cfg.nickname;
      snsRoot = cfg.snsRoot;
    });
    #ok();
  };

  public shared ({ caller }) func removeCanister(
    canisterId : Principal
  ) : async Result.Result<(), RemoveCanisterError> {
    removeCanisterFor(caller, canisterId);
  };

  func removeCanisterFor(
    caller : Principal,
    canisterId : Principal,
  ) : Result.Result<(), RemoveCanisterError> {
    if (caller.isAnonymous()) return #err(#anonymous);
    let userMap = switch (tracked.get(caller)) {
      case null { return #err(#notTracked) };
      case (?m) m;
    };
    switch (userMap.get(canisterId)) {
      case null { return #err(#notTracked) };
      case (?_cfg) {};
    };
    // Refusing mid-saga keeps `recordTopUp`'s post-await write from
    // resurrecting a zombie `topUpHistory` row for a no-longer-tracked
    // canister. Sagas are short — the caller retries when the in-flight
    // top-up settles.
    if (inFlightContains(caller, canisterId)) {
      return #err(#topUpInFlight);
    };
    removeTrackedEntry(caller, canisterId);
    #ok();
  };

  // Admin twin of removeCanister: an admin drops another owner's tracked
  // canister. Delegates to removeCanisterFor so the notTracked + topUpInFlight
  // guards (and the removeTrackedEntry mutation) are shared with the user path;
  // only the auth gate differs. No stable-state change beyond the existing
  // removeTrackedEntry, so nothing to migrate.
  public shared ({ caller }) func adminRemoveCanister(
    owner : Principal,
    canisterId : Principal,
  ) : async Result.Result<(), AdminRemoveCanisterError> {
    if (caller.isAnonymous()) return #err(#anonymous);
    if (not isAdmin(caller)) return #err(#notAdmin);
    switch (removeCanisterFor(owner, canisterId)) {
      case (#err(#anonymous)) { #err(#notTracked) }; // owner is a real pid; treat as not tracked
      case (#err(#notTracked)) { #err(#notTracked) };
      case (#err(#topUpInFlight)) { #err(#topUpInFlight) };
      case (#ok) {
        log(#info, #admin, "adminRemoveCanister owner=" # owner.toText() # " canister=" # canisterId.toText(), ?caller);
        #ok();
      };
    };
  };

  // Every AUTO-suspended entry (FailureStreak.autoSuspendedUntil), newest
  // suspension first, for the admin restore panel. Unpaged: suspended entries
  // are auto-removed 60 days on, so the set stays small.
  public shared query ({ caller }) func adminListAutoSuspended() : async Result.Result<[AdminSuspendedRow], AdminError> {
    if (caller.isAnonymous()) return #err(#anonymous);
    if (not isAdmin(caller)) return #err(#notAdmin);
    let threshold = tunable(MAX_CONSECUTIVE_TOPUP_FAILURES);
    let rows = List.empty<AdminSuspendedRow>();
    for ((owner, userMap) in tracked.entries()) {
      for ((canisterId, config) in userMap.entries()) {
        let streak = streakFor(owner, canisterId);
        switch (FailureStreak.autoSuspendedUntil(config, streak, threshold)) {
          case null {};
          case (?until) {
            rows.add({
              owner;
              canisterId;
              nickname = config.nickname;
              suspendedAt = Settings.suspendedAt(until);
              suspendedUntil = until;
              consecutiveFailures = streak;
              lastError = History.latestFailure(topUpsFor(owner, canisterId), readingsFor(canisterId));
            });
          };
        };
      };
    };
    #ok(rows.toArray().sort(func(a, b) { Nat.compare(b.suspendedAt, a.suspendedAt) }));
  };

  // Admin restore of an AUTO-suspended entry — e.g. after the 2026-12 ICPSwap
  // outage failed top-ups through no fault of the owner. Refuses a suspension
  // the owner set themselves. Delegates to setCanisterSuspendedFor, which also
  // clears the streak, so the entry gets the full threshold of retries again;
  // the next sweep services it.
  public shared ({ caller }) func adminRestoreAutoSuspended(
    owner : Principal,
    canisterId : Principal,
  ) : async Result.Result<(), AdminRestoreError> {
    if (caller.isAnonymous()) return #err(#anonymous);
    if (not isAdmin(caller)) return #err(#notAdmin);
    let config = switch (configFor(owner, canisterId)) {
      case null { return #err(#notTracked) };
      case (?c) c;
    };
    let threshold = tunable(MAX_CONSECUTIVE_TOPUP_FAILURES);
    if (FailureStreak.autoSuspendedUntil(config, streakFor(owner, canisterId), threshold) == null) {
      return #err(#notAutoSuspended);
    };
    // The entry is tracked (checked above), the only way this can fail.
    ignore setCanisterSuspendedFor(owner, canisterId, false);
    log(#info, #admin, "adminRestoreAutoSuspended owner=" # owner.toText() # " canister=" # canisterId.toText(), ?caller);
    #ok();
  };

  public shared ({ caller }) func recordCyclesNow(
    canisterId : Principal
  ) : async Result.Result<(), RecordCyclesError> {
    await recordCyclesNowFor(caller, canisterId, true);
  };

  // Spend `n` global tokens (DOS-2), all or nothing. Synchronous — the bucket
  // read-modify-write is atomic against concurrent callers (no `await`
  // between). Returns false when the aggregate rate cap is hit; callers map
  // that to `#rateLimited`.
  func consumeGlobalTokens(n : Nat) : Bool {
    let (next, granted) = TokenBucket.tryConsumeN(
      globalBucket,
      tunable(GLOBAL_BUCKET_CAPACITY),
      tunable(GLOBAL_BUCKET_REFILL_INTERVAL_NS),
      Int.abs(Time.now()),
      n,
    );
    globalBucket := next;
    granted;
  };

  func consumeGlobalToken() : Bool = consumeGlobalTokens(1);

  // Enforce the todo-24 manual-check rate cap for `account` against `canisterId`
  // and, if allowed, record the attempt. Synchronous (no `await`) so the
  // check-and-record is atomic against concurrent calls from the same account.
  func registerManualCheck(account : Principal, canisterId : Principal) : Result.Result<(), RecordCyclesError> {
    let prior = switch (manualChecks.get(account)) { case null { [] }; case (?cs) { cs } };
    switch (RateLimit.register(prior, canisterId, Int.abs(Time.now()))) {
      case (#denied) { #err(#rateLimited) };
      case (#ok next) { manualChecks.add(account, next); #ok() };
    };
  };

  func recordCyclesNowFor(
    caller : Principal,
    canisterId : Principal,
    enforceRateLimit : Bool,
  ) : async Result.Result<(), RecordCyclesError> {
    if (caller.isAnonymous()) return #err(#anonymous);
    let isTracked = switch (tracked.get(caller)) {
      case null { false };
      case (?userMap) {
        switch (userMap.get(canisterId)) {
          case null { false };
          case (?_cfg) { true };
        };
      };
    };
    if (not isTracked) return #err(#notTracked);
    // Rate-cap only the user-initiated paths (frontend "Record now"); the SNS
    // governance twin passes false so an adopted proposal never trips the cap.
    // Per-principal cap first (a single spamming principal hits its own cap
    // before it can drain the shared bucket), then the global bucket (DOS-2).
    if (enforceRateLimit) {
      switch (registerManualCheck(caller, canisterId)) {
        case (#err e) { return #err(e) };
        case (#ok) {};
      };
      if (not consumeGlobalToken()) return #err(#rateLimited);
    };
    // Record the reading and run this caller's own top-up only. Harvest and the
    // LP drain are owned by the recurring sweep (`performCycleCheck`); keeping
    // them off the user path drops a paid `feePoolBalance()` read per click and
    // removes a per-call amplifier from the abuse surface (DOS-2).
    await checkCanister(caller, canisterId);
    #ok();
  };

  // ---------------------------------------------------------------------------
  // SNS custom-function twins (US20). Execute twins delegate to the shared
  // `*For` helpers keyed to `caller` (the SNS governance canister when
  // invoked by an adopted proposal) and `Runtime.trap` on the error path so a
  // failed operation fails the proposal execution rather than reporting a
  // silent success. Validate twins run only the cheap synchronous input checks
  // the originals do up front and render a one-line summary (raw base units, no
  // formatting) — no inter-canister calls, no controllership probe.
  // ---------------------------------------------------------------------------

  // ---------------------------------------------------------------------------
  // SNS caller identification (US21). An adopted SNS proposal executes a generic
  // nervous-system function with the SNS *governance* canister as caller, but
  // [[Deposits]] requires treasury funds and tracking to key to the SNS *root*.
  // `refreshSnsRegistry` rebuilds the governance→root index from the NNS
  // SNS-Wasm registry — mirroring `refreshControllers`: wrap in try/catch and
  // swallow errors (no caller to surface to at startup). `resolveSnsRoot`
  // returns the cached root and, on a miss, does one live refresh then
  // re-checks, so a newly-launched SNS resolves on first use. Every `sns*`
  // execute twin resolves through this and keys to the root; `requireSnsRoot`
  // traps for an unrecognized caller — the same failed-proposal semantics the
  // twins use for #err.
  // ---------------------------------------------------------------------------

  func refreshSnsRegistry() : async () {
    try {
      let { instances } = await snsWasm.list_deployed_snses({});
      let fresh = Map.empty<Principal, Principal>();
      for (sns in instances.vals()) {
        switch (sns.governance_canister_id, sns.root_canister_id) {
          case (?gov, ?root) { fresh.add(gov, root) };
          case _ {};
        };
      };
      snsRootByGovernance := fresh;
    } catch (_) {};
  };

  func resolveSnsRoot(caller : Principal) : async ?Principal {
    if (caller.isAnonymous()) return null;
    switch (snsRootByGovernance.get(caller)) {
      case (?root) { ?root };
      case null {
        // Throttle the live registry refresh (DOS-3/AUTH-6): claim the window
        // synchronously, BEFORE the await, so a burst of concurrent misses from
        // unrecognized/rotating callers triggers at most one `list_deployed_snses`
        // per window. A genuinely new SNS resolves on the next call after it.
        let now = Int.abs(Time.now());
        if (now >= lastSnsRefreshNs + tunable(SNS_REFRESH_MIN_INTERVAL_NS)) {
          lastSnsRefreshNs := now;
          await refreshSnsRegistry();
        };
        snsRootByGovernance.get(caller);
      };
    };
  };

  // Reverse lookup of `snsRootByGovernance` (governance → root). The admin-
  // facing propose methods have the root but proposals go to governance; no
  // existing path derives governance from a root. Refreshes the registry
  // (throttled, same as resolveSnsRoot) when the root is unknown.
  func snsGovernanceForRoot(root : Principal) : async ?Principal {
    func scan() : ?Principal {
      for ((governance, r) in snsRootByGovernance.entries()) {
        if (r == root) return ?governance;
      };
      null;
    };
    switch (scan()) {
      case (?g) { ?g };
      case null {
        let now = Int.abs(Time.now());
        if (now >= lastSnsRefreshNs + tunable(SNS_REFRESH_MIN_INTERVAL_NS)) {
          lastSnsRefreshNs := now;
          await refreshSnsRegistry();
        };
        scan();
      };
    };
  };

  func requireSnsRoot(resolved : ?Principal, method : Text) : Principal {
    switch (resolved) {
      case (?root) { root };
      case null { Runtime.trap(method # ": caller is not a recognized SNS") };
    };
  };

  // True iff `p` is a known SNS root (a value in the governance→root map). For
  // SNS registrations the tracking `owner` IS the root, so this routes reads
  // through the root summary instead of the blackhole.
  func isKnownSnsRoot(p : Principal) : Bool {
    for (root in snsRootByGovernance.values()) { if (root == p) return true };
    false;
  };

  // Read cycle balances for an SNS's canisters from its root. One update call
  // (root fans out canister_status to its DAO's canisters). Returns
  // (canisterId, cycles) for every summary entry carrying both a canister_id and
  // a status; #err on trap / unreachable root. The result is an array (not a
  // Map) because an `async` return type must be shared.
  func snsRootCycles(root : Principal) : async Result.Result<[(Principal, Nat)], Text> {
    let summary = try {
      await snsRoot(root).get_sns_canisters_summary({ update_canister_list = null });
    } catch (e) {
      return #err("sns root unreachable: " # e.message());
    };
    let acc = List.empty<(Principal, Nat)>();
    for (opt in [summary.root, summary.swap, summary.ledger, summary.index, summary.governance].vals()) {
      switch (opt) { case (?s) { addSummaryCycles(acc, s) }; case null {} };
    };
    for (s in summary.dapps.vals()) { addSummaryCycles(acc, s) };
    for (s in summary.archives.vals()) { addSummaryCycles(acc, s) };
    #ok(acc.toArray());
  };

  // First tracked root of `owner` whose list_sns_canisters contains
  // `canisterId` — the upsert fallback when the blackhole probe fails. A root
  // that traps or is unreachable is treated as no-match, not fatal: the user
  // sees the combined not-verifiable error and can retry.
  //
  // A concurrent removeTrackedSns can commit between this function's awaits, so
  // a just-verified stamp can reference a root the user no longer tracks. This
  // is benign: the money is the user's own, the entry is removable via
  // removeCanister, and the next re-upsert re-verifies (refreshing the stamp).
  func trackedSnsMatch(owner : Principal, canisterId : Principal) : async ?Principal {
    let roots = switch (userTrackedSnsRoots.get(owner)) {
      case null { return null };
      case (?s) { s.values().toArray() };
    };
    for (root in roots.vals()) {
      let listing = try {
        ?(await snsRoot(root).list_sns_canisters({}));
      } catch (_) { null };
      switch (listing) {
        case (?res) { if (SnsCanisters.contains(res, canisterId)) return ?root };
        case null {};
      };
    };
    null;
  };

  func addSummaryCycles(into : List.List<(Principal, Nat)>, s : SnsCanisterSummary) {
    switch (s.canister_id, s.status) {
      case (?id, ?st) { into.add((id, st.cycles)) };
      case _ {};
    };
  };

  // Look up one canister's cycles in an snsRootCycles result (linear scan; SNS
  // summaries are small).
  func findCycles(pairs : [(Principal, Nat)], id : Principal) : ?Nat {
    for ((cid, cycles) in pairs.vals()) { if (cid == id) return ?cycles };
    null;
  };

  public shared ({ caller }) func snsWithdraw(arg : SnsWithdrawArg) : async () {
    let root = requireSnsRoot(await resolveSnsRoot(caller), "snsWithdraw");
    let governance = caller;
    let dest = SnsWithdraw.resolveDestination(arg.token, snsWithdrawDestination.get(root), governance);

    // Non-ICP only: ICP is locked to the treasury (governance default account),
    // which is never a minting account. For other tokens, refuse to burn.
    switch (arg.token) {
      case (#ICP) {};
      case (_) {
        let ledger : ICRC1.Self = actor (Tokens.ledgerCanisterId(arg.token).toText());
        let minting = await ledger.icrc1_minting_account();
        if (SnsWithdraw.isMintingAccount(dest, minting)) {
          Runtime.trap(
            "snsWithdraw: refusing to send " # Tokens.toText(arg.token)
            # " to the ledger's minting (burn) account; set a destination via 'Unicycle: Set Withdraw Destination'"
          );
        };
      };
    };

    switch (await doWithdrawTransfer(root, dest, root, arg.token, arg.amount)) {
      case (#ok _) {};
      case (#err e) { Runtime.trap("snsWithdraw: " # debug_show e) };
    };
  };

  public shared ({ caller }) func snsUpsertCanister(arg : SnsUpsertCanisterArg) : async () {
    let root = requireSnsRoot(await resolveSnsRoot(caller), "snsUpsertCanister");
    switch (await upsertCanisterFor(root, arg.canisterId, arg.config, #snsProposal)) {
      case (#ok _) {};
      case (#err e) { Runtime.trap("snsUpsertCanister: " # debug_show e) };
    };
  };

  public shared ({ caller }) func snsSetCanisterSuspended(arg : SnsSetSuspendedArg) : async () {
    let root = requireSnsRoot(await resolveSnsRoot(caller), "snsSetCanisterSuspended");
    switch (setCanisterSuspendedFor(root, arg.canisterId, arg.suspend)) {
      case (#ok _) {};
      case (#err e) { Runtime.trap("snsSetCanisterSuspended: " # debug_show e) };
    };
  };

  public shared ({ caller }) func snsRemoveCanister(arg : SnsRemoveCanisterArg) : async () {
    let root = requireSnsRoot(await resolveSnsRoot(caller), "snsRemoveCanister");
    switch (removeCanisterFor(root, arg.canisterId)) {
      case (#ok _) {};
      case (#err e) { Runtime.trap("snsRemoveCanister: " # debug_show e) };
    };
  };

  public shared ({ caller }) func snsRecordCyclesNow(arg : SnsRecordCyclesArg) : async () {
    let root = requireSnsRoot(await resolveSnsRoot(caller), "snsRecordCyclesNow");
    switch (await recordCyclesNowFor(root, arg.canisterId, false)) {
      case (#ok _) {};
      case (#err e) { Runtime.trap("snsRecordCyclesNow: " # debug_show e) };
    };
  };

  public func snsWithdrawValidate(arg : SnsWithdrawArg) : async SnsValidateResult {
    if (arg.amount == 0) return #Err("amount must be > 0");
    #Ok(
      "Withdraw " # arg.amount.toText() # " " # Tokens.toText(arg.token)
      # " base units from the SNS's Unicycle deposit subaccount to "
      # (switch (arg.token) {
          case (#ICP) { "the SNS treasury." };
          case (_) { "the SNS's configured withdraw destination (default: the SNS governance account)." };
        })
    );
  };

  public func snsUpsertCanisterValidate(arg : SnsUpsertCanisterArg) : async SnsValidateResult {
    if (arg.config.minCycleBalance == 0) return #Err("minCycleBalance must be > 0");
    if (arg.config.cycleTopUpAmount == 0) return #Err("cycleTopUpAmount must be > 0");
    #Ok(
      "Track " # arg.canisterId.toText()
      # ": min " # arg.config.minCycleBalance.toText()
      # ", top-up " # arg.config.cycleTopUpAmount.toText() # "."
    );
  };

  public func snsSetCanisterSuspendedValidate(arg : SnsSetSuspendedArg) : async SnsValidateResult {
    #Ok(
      "Set suspension of " # arg.canisterId.toText() # " to "
      # (if (arg.suspend) "suspended" else "active") # "."
    );
  };

  public func snsRemoveCanisterValidate(arg : SnsRemoveCanisterArg) : async SnsValidateResult {
    #Ok("Stop tracking " # arg.canisterId.toText() # ".");
  };

  public func snsRecordCyclesNowValidate(arg : SnsRecordCyclesArg) : async SnsValidateResult {
    #Ok("Record a cycle reading now for " # arg.canisterId.toText() # ".");
  };

  // The exact deposit account an SNS's treasury transfers ICP/tcycles into:
  // `{ owner = backend; subaccount = Subaccount.ofPrincipal(root) }`, keyed to
  // the SNS *root*. Resolves the governance caller → root, so it doubles as the
  // "does Unicycle recognize my SNS?" check — `null` for an unrecognized
  // governance principal. An update method (not `query`) so a cache miss
  // triggers the live registry refresh in `resolveSnsRoot`.
  public func getSnsDepositAccount(governance : Principal) : async ?ICRC2.Account {
    switch (await resolveSnsRoot(governance)) {
      case null { null };
      case (?root) {
        ?{
          owner = Principal.fromActor(self);
          subaccount = ?Subaccount.ofPrincipal(root);
        };
      };
    };
  };

  // ---------------------------------------------------------------------------
  // SNS proposal-submission neuron + Motion submission (US22). The SNS hotkeys a
  // neuron to the backend (done SNS-side via `add_neuron_permissions`) and
  // records *which* neuron via the root-keyed `snsSetProposalNeuron` twin; the
  // backend can then call that SNS's governance `manage_neuron` to make a
  // proposal. US22 proves the round-trip with the simplest proposal — a Motion —
  // which needs no pre-registered generic function (that is US23) yet exercises
  // the exact hotkey path the later automation (US24–US26) builds on.
  // ---------------------------------------------------------------------------

  // SNS-only execute twin (US22) mirroring the US21 twins: resolves the
  // governance caller → SNS root and records the proposal neuron against it.
  // There is no plain-user equivalent — configuring a proposal neuron is an
  // SNS-only operation. Traps (failing the proposal) on an unrecognized caller
  // or a non-32-byte id.
  public shared ({ caller }) func snsSetProposalNeuron(arg : SnsSetProposalNeuronArg) : async () {
    let root = requireSnsRoot(await resolveSnsRoot(caller), "snsSetProposalNeuron");
    if (arg.neuronId.size() != 32) {
      Runtime.trap("snsSetProposalNeuron: neuronId must be 32 bytes");
    };
    snsProposalNeuron.add(root, arg.neuronId);
    log(#info, #sns, "snsSetProposalNeuron for root " # root.toText(), ?caller);
  };

  public func snsSetProposalNeuronValidate(arg : SnsSetProposalNeuronArg) : async SnsValidateResult {
    if (arg.neuronId.size() != 32) return #Err("neuronId must be 32 bytes");
    #Ok(
      "Set the Unicycle proposal-submission neuron for this SNS ("
      # arg.neuronId.size().toText() # "-byte id)."
    );
  };

  // The neuron an SNS has recorded for Unicycle to submit proposals through
  // (US22), keyed to the SNS *root*. Resolves the governance caller → root, so
  // it returns `null` for an unrecognized governance principal or an SNS that
  // has not recorded a neuron. An update method (not `query`) so a cache miss
  // triggers the live registry refresh in `resolveSnsRoot`, mirroring
  // `getSnsDepositAccount`.
  public func getSnsProposalNeuron(governance : Principal) : async ?Blob {
    switch (await resolveSnsRoot(governance)) {
      case null { null };
      case (?root) { snsProposalNeuron.get(root) };
    };
  };

  // ---------------------------------------------------------------------------
  // SNS admin grant + act-on-behalf (US27). The first SNS story to reach the
  // frontend. (a) The grant: an SNS designates an admin principal via the
  // root-keyed SNS-only `snsGrantAdmin` twin, mirroring `snsSetProposalNeuron`.
  // (b) Acting on behalf: that admin signs into the frontend and runs the
  // canister-management ops keyed to the SNS root via the `asSns*` family, which
  // authorizes `caller ∈ snsAdmins[root]` (synchronously, before any await) then
  // delegates to the same `*For(root, …)` helpers the US21 twins use. Treasury
  // movement (deposit/withdraw) is deliberately excluded — money stays
  // proposal-gated.
  // ---------------------------------------------------------------------------

  // SNS-only execute twin (US27) mirroring `snsSetProposalNeuron`: resolve the
  // governance caller → root and add the admin against it. No plain-user
  // equivalent — only the SNS may name its admins. Traps (failing the proposal)
  // on an unrecognized caller or an anonymous admin.
  public shared ({ caller }) func snsGrantAdmin(arg : SnsGrantAdminArg) : async () {
    let root = requireSnsRoot(await resolveSnsRoot(caller), "snsGrantAdmin");
    if (arg.admin.isAnonymous()) { Runtime.trap("snsGrantAdmin: admin must not be anonymous") };
    snsAddAdmin(root, arg.admin);
    log(#info, #sns, "snsGrantAdmin " # arg.admin.toText() # " for root " # root.toText(), ?caller);
  };

  public func snsGrantAdminValidate(arg : SnsGrantAdminArg) : async SnsValidateResult {
    if (arg.admin.isAnonymous()) return #Err("admin must not be anonymous");
    #Ok("Grant Unicycle admin access on this SNS's behalf to " # arg.admin.toText() # ".");
  };

  // SNS-only execute twin (US28) mirroring `snsGrantAdmin`: resolve the
  // governance caller → root and remove one admin against it. Idempotent — a
  // not-currently-an-admin target (or a re-run revoke proposal) is harmless.
  public shared ({ caller }) func snsRevokeAdmin(arg : SnsRevokeAdminArg) : async () {
    let root = requireSnsRoot(await resolveSnsRoot(caller), "snsRevokeAdmin");
    if (arg.admin.isAnonymous()) { Runtime.trap("snsRevokeAdmin: admin must not be anonymous") };
    snsRemoveAdmin(root, arg.admin);
    log(#info, #sns, "snsRevokeAdmin " # arg.admin.toText() # " for root " # root.toText(), ?caller);
  };

  public func snsRevokeAdminValidate(arg : SnsRevokeAdminArg) : async SnsValidateResult {
    if (arg.admin.isAnonymous()) return #Err("admin must not be anonymous");
    #Ok("Revoke Unicycle admin access on this SNS's behalf from " # arg.admin.toText() # ".");
  };

  // The admins an SNS has authorized (US27), keyed to the SNS *root*. Resolves
  // the governance caller → root, mirroring `getSnsProposalNeuron`: `null` for an
  // unrecognized governance principal, `?[]` for a recognized SNS with no admins
  // yet. An update method (not `query`) so a cache miss refreshes the registry.
  public func getSnsAdmins(governance : Principal) : async ?[Principal] {
    switch (await resolveSnsRoot(governance)) {
      case null { null };
      case (?root) {
        switch (snsAdmins.get(root)) {
          case null { ?[] };
          case (?set) { ?set.values().toArray() };
        };
      };
    };
  };

  // The SNS roots the caller administers (US27) — the frontend "Acting as"
  // switcher reads this for the signed-in identity. A `query` keyed to caller:
  // `[]` if anonymous, else the roots whose admin set contains the caller.
  public shared query ({ caller }) func getMySnsAdminRoots() : async [Principal] {
    if (caller.isAnonymous()) return [];
    snsAdmins.entries()
      .filter(func((_root, set)) { set.contains(caller) })
      .map(func((root, _set)) { root })
      .toArray();
  };

  // Every SNS root onboarded to Unicycle — the frontend's "SNS DAO" nav section
  // reads this so any signed-in user can browse an onboarded SNS's cycle data
  // read-only. Same membership test `requireSnsReadable` gates public reads on.
  // Each root carries its governance canister, the reverse of the
  // `snsRootByGovernance` index, so the SNS page can address governance without
  // a round trip to the SNS root canister's `list_sns_canisters`. `governance`
  // is `?` because the index is a rebuildable cache, but a miss is unreachable
  // for these roots: onboarding runs `snsSetProposalNeuron` from the governance
  // caller through `resolveSnsRoot`, which is this same index — an entry here
  // could not exist without one there. Stays a `query`: unlike
  // `snsGovernanceForRoot`, it never refreshes the registry on a miss.
  public query func getOnboardedSnsRoots() : async [Types.OnboardedSns] {
    let governanceByRoot = Map.empty<Principal, Principal>();
    for ((governance, root) in snsRootByGovernance.entries()) {
      governanceByRoot.add(root, governance);
    };
    snsProposalNeuron.keys()
      .map(func(root : Principal) : Types.OnboardedSns { { root; governance = governanceByRoot.get(root) } })
      .toArray();
  };

  // Root-keyed twin of `getSnsProposalNeuron`, which takes a governance
  // principal and must `await resolveSnsRoot` to get here. A caller that
  // already holds the root needs no resolution, so this stays a `query` — the
  // Proposals tab reads it to badge proposals submitted by this neuron.
  // Exposes nothing new: `getOnboardedSnsRoots` is already a public query over
  // this map's keys, and a neuron id is public governance data (every proposal
  // it submits carries it in `proposer`).
  public query func getSnsProposalNeuronByRoot(root : Principal) : async ?Blob {
    snsProposalNeuron.get(root);
  };

  // ---------------------------------------------------------------------------
  // User-tracked SNSes: a signed-in user picks SNSes to help fund from their
  // own deposit subaccount. Tracking an SNS only creates the association (and
  // the frontend nav page); canisters are added one-by-one through the normal
  // upsertCanister path, which falls back to these roots when the blackhole
  // probe fails.
  // ---------------------------------------------------------------------------

  public shared ({ caller }) func addTrackedSns(root : Principal) : async Result.Result<(), AddTrackedSnsError> {
    if (caller.isAnonymous()) return #err(#anonymous);
    // Known-root check with the same throttled live refresh resolveSnsRoot
    // uses, so a newly launched SNS resolves on first use.
    if (not isKnownSnsRoot(root)) {
      let now = Int.abs(Time.now());
      if (now >= lastSnsRefreshNs + tunable(SNS_REFRESH_MIN_INTERVAL_NS)) {
        lastSnsRefreshNs := now;
        await refreshSnsRegistry();
      };
      if (not isKnownSnsRoot(root)) return #err(#notAnSnsRoot);
    };
    // (Re-)read after the potential await — the set may have changed mid-call.
    let set = switch (userTrackedSnsRoots.get(caller)) {
      case (?s) s;
      case null {
        let fresh = Set.empty<Principal>();
        userTrackedSnsRoots.add(caller, fresh);
        fresh;
      };
    };
    if (set.contains(root)) return #err(#alreadyTracked);
    if (set.size() >= tunable(MAX_TRACKED_SNS_PER_USER)) {
      return #err(#limitReached { maxTrackedSns = tunable(MAX_TRACKED_SNS_PER_USER) });
    };
    set.add(root);
    log(#info, #sns, "addTrackedSns " # root.toText(), ?caller);
    #ok();
  };

  // Cascade removal: drops the root from the caller's set AND every tracked
  // entry the caller stamped with it (via removeTrackedEntry, so top-up
  // history and shared readings are cleaned like a normal removal). Refuses
  // the whole call if any affected canister has a top-up in flight — mirrors
  // removeCanister; the caller retries when the saga settles. Returns the
  // number of canisters untracked; removing an untracked root is a 0 no-op.
  public shared ({ caller }) func removeTrackedSns(root : Principal) : async Result.Result<Nat, RemoveTrackedSnsError> {
    if (caller.isAnonymous()) return #err(#anonymous);
    let set = switch (userTrackedSnsRoots.get(caller)) {
      case null { return #ok(0) };
      case (?s) s;
    };
    if (not set.contains(root)) return #ok(0);
    let stamped = switch (tracked.get(caller)) {
      case null { [] };
      case (?userMap) {
        // Pair each entry with the source it currently reads through, so the
        // cascade can spare entries that have flipped to the blackhole — those
        // left the DAO but are still readable on their own, and dropping them
        // would silently untrack a canister the user can legitimately keep
        // funding.
        let withSource = List.empty<(Principal, CanisterConfig, Types.ReadSource)>();
        for ((id, cfg) in userMap.entries()) {
          withSource.add((id, cfg, ReadRoute.primaryFor(readSource.get(id), candidateRootFor(caller, cfg))));
        };
        Tracking.stampedWith(withSource.toArray(), root);
      };
    };
    for (canisterId in stamped.vals()) {
      if (inFlightContains(caller, canisterId)) return #err(#topUpInFlight);
    };
    for (canisterId in stamped.vals()) { removeTrackedEntry(caller, canisterId) };
    ignore set.delete(root);
    if (set.size() == 0) { ignore userTrackedSnsRoots.delete(caller) };
    log(#info, #sns, "removeTrackedSns " # root.toText() # " (untracked " # stamped.size().toText() # " canisters)", ?caller);
    #ok(stamped.size());
  };

  public shared query ({ caller }) func getMyTrackedSnsRoots() : async [Principal] {
    if (caller.isAnonymous()) return [];
    switch (userTrackedSnsRoots.get(caller)) {
      case null { [] };
      case (?s) { s.values().toArray() };
    };
  };

  // Act-on-behalf family (US27): each *mutating* method authorizes
  // `caller ∈ snsAdmins[root]` via `requireSnsAdmin` (which *traps* on failure,
  // before any await) then delegates to the existing `*For(root, …)` helper,
  // returning its Result unchanged. Surface = canister-management only.
  //
  // The three queries use the looser `requireSnsReadable`: an onboarded SNS's
  // cycle data is public, so any caller may read it; a non-onboarded root still
  // requires admin.
  public shared query ({ caller }) func asSnsGetTrackedCanisters(root : Principal) : async [TrackedCanister] {
    requireSnsReadable(caller, root, "asSnsGetTrackedCanisters");
    switch (tracked.get(root)) {
      case null { [] };
      case (?userMap) {
        userMap.entries().map(
          func((id, cfg)) { { canisterId = id; config = cfg } }
        ).toArray();
      };
    };
  };

  public shared query ({ caller }) func asSnsGetCanisterHistory(
    root : Principal,
    canisterId : Principal,
  ) : async ?CanisterHistory {
    requireSnsReadable(caller, root, "asSnsGetCanisterHistory");
    switch (tracked.get(root)) {
      case null { null };
      case (?userMap) {
        switch (userMap.get(canisterId)) {
          case null { null };
          case (?cfg) {
            ?{
              canisterId;
              config = cfg;
              readings = readingsFor(canisterId);
              topUps = topUpsFor(root, canisterId);
              consecutiveFailures = streakFor(root, canisterId);
            };
          };
        };
      };
    };
  };

  public shared query ({ caller }) func asSnsGetFleetSummary(root : Principal) : async [CanisterHistory] {
    requireSnsReadable(caller, root, "asSnsGetFleetSummary");
    fleetSummaryFor(root);
  };

  public shared ({ caller }) func asSnsUpsertCanister(
    root : Principal,
    canisterId : Principal,
    config : CanisterConfig,
  ) : async Result.Result<(), UpsertCanisterError> {
    requireSnsAdmin(caller, root, "asSnsUpsertCanister");
    await upsertCanisterFor(root, canisterId, config, #snsAdmin);
  };

  public shared ({ caller }) func asSnsSetCanisterSuspended(
    root : Principal,
    canisterId : Principal,
    suspend : Bool,
  ) : async Result.Result<(), SuspendCanisterError> {
    requireSnsAdmin(caller, root, "asSnsSetCanisterSuspended");
    setCanisterSuspendedFor(root, canisterId, suspend);
  };

  public shared ({ caller }) func asSnsRemoveCanister(
    root : Principal,
    canisterId : Principal,
  ) : async Result.Result<(), RemoveCanisterError> {
    requireSnsAdmin(caller, root, "asSnsRemoveCanister");
    removeCanisterFor(root, canisterId);
  };

  public shared ({ caller }) func asSnsRecordCyclesNow(
    root : Principal,
    canisterId : Principal,
  ) : async Result.Result<(), RecordCyclesError> {
    requireSnsAdmin(caller, root, "asSnsRecordCyclesNow");
    await recordCyclesNowFor(root, canisterId, true);
  };

  // ---------------------------------------------------------------------------
  // Admin-initiated config-change proposals. Admins cannot set the Deposit /
  // Report / DrainAlert configs directly (those stay proposal-gated behind the
  // sns* twins); instead these methods submit an
  // ExecuteGenericNervousSystemFunction proposal through the SNS's hotkeyed
  // neuron on the admin's behalf. Config changes only when the SNS votes to
  // adopt. The #ok Nat is the governance proposal id.
  // ---------------------------------------------------------------------------

  // Shared engine: resolve governance + neuron, discover the registered
  // function id for the target twin (same self-discovery as snsDeregister —
  // the backend never stores baseFunctionId), then submit. Callers must have
  // admin-gated (requireSnsAdmin traps before any await) and pre-built the
  // summary and candid payload.
  func proposeSnsConfigChange(
    caller : Principal,
    root : Principal,
    targetMethod : Text,
    title : Text,
    summary : Text,
    payload : Blob,
  ) : async Result.Result<Nat, Text> {
    let governance = switch (await snsGovernanceForRoot(root)) {
      case (?g) g;
      case null { return #err("no governance canister known for this SNS root") };
    };
    let neuronId = switch (snsProposalNeuron.get(root)) {
      case (?n) n;
      case null { return #err("no proposal neuron configured for this SNS") };
    };
    let gov : actor {
      list_nervous_system_functions : shared () -> async Types.SnsListFunctionsResponse;
    } = actor (governance.toText());
    let listed = try { (await gov.list_nervous_system_functions()).functions } catch (e) {
      return #err("could not list SNS functions: " # e.message());
    };
    let matches = SnsDeregister.functionsToRemove(listed, Principal.fromActor(self), [targetMethod]);
    if (matches.size() == 0) {
      return #err(targetMethod # " is not registered as a custom function on this SNS");
    };
    let functionId = matches[0].0;
    let result = await submitSnsProposal(
      governance,
      neuronId,
      title,
      summary,
      #ExecuteGenericNervousSystemFunction({ function_id = functionId; payload }),
    );
    switch (result) {
      case (#ok(id)) {
        log(#info, #sns, "proposed " # targetMethod # " for root " # root.toText() # " (proposal " # id.toText() # ")", ?caller);
      };
      case (#err(e)) {
        log(#warn, #sns, "propose " # targetMethod # " for root " # root.toText() # " failed: " # e, ?caller);
      };
    };
    result;
  };

  public shared ({ caller }) func asSnsProposeSetDepositConfig(
    root : Principal,
    arg : SnsSetDepositConfigArg,
  ) : async Result.Result<Nat, Text> {
    requireSnsAdmin(caller, root, "asSnsProposeSetDepositConfig");
    let summary = SnsPropose.depositSummary(snsDepositConfig.get(root), arg, caller);
    await proposeSnsConfigChange(caller, root, "snsSetDepositConfig", "Unicycle: update deposit auto-top-up config", summary, to_candid (arg));
  };

  public shared ({ caller }) func asSnsProposeSetReportConfig(
    root : Principal,
    arg : SnsSetReportConfigArg,
  ) : async Result.Result<Nat, Text> {
    requireSnsAdmin(caller, root, "asSnsProposeSetReportConfig");
    let summary = SnsPropose.reportSummary(snsReportConfig.get(root), arg, caller);
    await proposeSnsConfigChange(caller, root, "snsSetReportConfig", "Unicycle: update cycle report cadence", summary, to_candid (arg));
  };

  public shared ({ caller }) func asSnsProposeSetDrainAlertConfig(
    root : Principal,
    arg : SnsSetDrainAlertConfigArg,
  ) : async Result.Result<Nat, Text> {
    requireSnsAdmin(caller, root, "asSnsProposeSetDrainAlertConfig");
    let summary = SnsPropose.drainAlertSummary(snsDrainAlertConfig.get(root), arg, caller);
    await proposeSnsConfigChange(caller, root, "snsSetDrainAlertConfig", "Unicycle: update cycle drain alerts", summary, to_candid (arg));
  };

  public shared ({ caller }) func asSnsProposeUpsertCanister(
    root : Principal,
    arg : SnsUpsertCanisterArg,
  ) : async Result.Result<Nat, Text> {
    requireSnsAdmin(caller, root, "asSnsProposeUpsertCanister");
    // Unlike its siblings this one reads the SNS summary before submitting —
    // not as a gate (the authoritative check runs when governance executes the
    // twin) but so the rendered summary can state whether the canister is
    // outside the DAO's control. Admins normally arrive here from a
    // `#requiresProposal` rejection, which already established that the
    // blackhole can read it.
    let daoControlled = await snsSummaryHas(root, arg.canisterId);
    let summary = SnsPropose.upsertSummary(configFor(root, arg.canisterId), arg, daoControlled, caller);
    await proposeSnsConfigChange(caller, root, "snsUpsertCanister", "Unicycle: track canister", summary, to_candid (arg));
  };

  // ---------------------------------------------------------------------------
  // Automatic deposit top-up config (US24). An SNS configures a minimum balance
  // and a deposit amount (both ICP e8s) for its Unicycle deposit subaccount; the
  // recurring `performCycleCheck` then submits a `TransferSnsTreasuryFunds` proposal
  // when the balance falls below the minimum (see `checkSnsDeposit`). Backend-only
  // like US22/US23 — the SNS sets config by proposal, not the frontend.
  // ---------------------------------------------------------------------------

  // SNS-only execute twin mirroring the US21/US22 twins: resolve caller → root,
  // validate, store. Also clears the resubmit cooldown so changed settings take
  // effect on the very next check.
  public shared ({ caller }) func snsSetDepositConfig(arg : SnsSetDepositConfigArg) : async () {
    let root = requireSnsRoot(await resolveSnsRoot(caller), "snsSetDepositConfig");
    if (arg.minBalanceE8s > 0 and arg.depositAmountE8s == 0) {
      Runtime.trap("snsSetDepositConfig: depositAmountE8s must be > 0 when minBalanceE8s > 0");
    };
    snsDepositConfig.add(root, arg);
    ignore snsLastDepositProposal.delete(root);   // act on new settings immediately
    log(#info, #sns, "snsSetDepositConfig for root " # root.toText() # ": " # debug_show arg, ?caller);
  };

  public func snsSetDepositConfigValidate(arg : SnsSetDepositConfigArg) : async SnsValidateResult {
    if (arg.minBalanceE8s == 0) return #Ok("Disable Unicycle auto-deposit for this SNS (min balance 0).");
    if (arg.depositAmountE8s == 0) return #Err("depositAmountE8s must be > 0 when minBalanceE8s > 0");
    #Ok(
      "Auto-deposit: when this SNS's Unicycle ICP deposit balance falls below "
      # NumFmt.icpE8s(arg.minBalanceE8s) # ", submit a proposal to transfer "
      # NumFmt.icpE8s(arg.depositAmountE8s) # " from the SNS treasury. Cycle usage report "
      # (if (arg.includeReport) { "included." } else { "omitted." })
    );
  };

  // The deposit auto-top-up config an SNS has set (US24), keyed to the SNS root.
  // Resolves the governance caller → root, so it returns `null` for an
  // unrecognized governance principal or an SNS that has not set a config. An
  // update method (not `query`) so a cache miss triggers the live registry
  // refresh in `resolveSnsRoot`, mirroring `getSnsProposalNeuron`.
  public func getSnsDepositConfig(governance : Principal) : async ?SnsSetDepositConfigArg {
    switch (await resolveSnsRoot(governance)) {
      case null { null };
      case (?root) { snsDepositConfig.get(root) };
    };
  };

  // SNS-only execute twin: set the destination for non-ICP (ICRC) token
  // withdrawals, keyed to the SNS root. ICP withdrawals always go to the
  // treasury and ignore this setting. The runtime burn guard in `snsWithdraw`
  // still refuses a destination that turns out to be a ledger's minting account.
  public shared ({ caller }) func snsSetWithdrawDestination(arg : SnsSetWithdrawDestinationArg) : async () {
    let root = requireSnsRoot(await resolveSnsRoot(caller), "snsSetWithdrawDestination");
    if (arg.destination.owner.isAnonymous()) {
      Runtime.trap("snsSetWithdrawDestination: destination owner must not be anonymous");
    };
    snsWithdrawDestination.add(root, arg.destination);
    log(#info, #sns, "snsSetWithdrawDestination for root " # root.toText() # ": " # debug_show arg.destination, ?caller);
  };

  public func snsSetWithdrawDestinationValidate(arg : SnsSetWithdrawDestinationArg) : async SnsValidateResult {
    if (arg.destination.owner.isAnonymous()) return #Err("destination owner must not be anonymous");
    #Ok(
      "Set the destination for non-ICP (ICRC) token withdrawals from this SNS's Unicycle account to owner "
      # arg.destination.owner.toText()
      # (switch (arg.destination.subaccount) { case null { " (default subaccount)." }; case (?_) { " (custom subaccount)." } })
      # " ICP withdrawals always go to the SNS treasury."
    );
  };

  // Effective non-ICP withdraw destination for an SNS, keyed by governance →
  // root. Returns the configured account (explicit = true) or the governance
  // default account (explicit = false) so the default is visible even when
  // unset. `null` only for an unrecognized governance principal. Update method
  // (not `query`) so a cache miss triggers the registry refresh in
  // `resolveSnsRoot`, mirroring `getSnsDepositConfig`.
  public func getSnsWithdrawDestination(governance : Principal) : async ?SnsWithdrawDestinationInfo {
    switch (await resolveSnsRoot(governance)) {
      case null { null };
      case (?root) {
        switch (snsWithdrawDestination.get(root)) {
          case (?acct) { ?{ destination = acct; explicit = true } };
          case null { ?{ destination = { owner = governance; subaccount = null }; explicit = false } };
        };
      };
    };
  };

  // ---------------------------------------------------------------------------
  // Recurring cycle-usage report config (US25). An SNS configures a cadence (in
  // days); the recurring `performCycleCheck` then submits a `#Motion` proposal whose
  // body is the cycle-usage report for the period since the previous one whenever a
  // report is due (see `checkSnsReport`). Backend-only like US22–US24 — the SNS sets config by
  // proposal, never the frontend.
  // ---------------------------------------------------------------------------

  // SNS-only execute twin mirroring `snsSetDepositConfig`: resolve caller → root,
  // store, then clear the cadence timestamp so a new cadence acts on the very
  // next check (and enabling sends an immediate first report).
  public shared ({ caller }) func snsSetReportConfig(arg : SnsSetReportConfigArg) : async () {
    let root = requireSnsRoot(await resolveSnsRoot(caller), "snsSetReportConfig");
    snsReportConfig.add(root, arg);
    ignore snsLastReportProposal.delete(root);   // new cadence → due on next check
    log(#info, #sns, "snsSetReportConfig for root " # root.toText() # ": " # debug_show arg, ?caller);
  };

  public func snsSetReportConfigValidate(arg : SnsSetReportConfigArg) : async SnsValidateResult {
    if (arg.cadenceDays == 0) return #Ok("Disable recurring Unicycle cycle-usage reports for this SNS.");
    #Ok(
      "Submit a Unicycle cycle-usage report motion proposal every "
      # arg.cadenceDays.toText()
      # " day(s), summarizing cycles burned, top-ups, ICP converted to cycles and the "
      # "heaviest-burning canisters since the previous report, with a link to this SNS's Unicycle page."
    );
  };

  // The report cadence an SNS has set (US25), keyed to the SNS root. An update
  // method (not `query`) so a cache miss triggers the live registry refresh in
  // `resolveSnsRoot`, mirroring `getSnsDepositConfig`.
  public func getSnsReportConfig(governance : Principal) : async ?SnsSetReportConfigArg {
    switch (await resolveSnsRoot(governance)) {
      case null { null };
      case (?root) { snsReportConfig.get(root) };
    };
  };

  // ---------------------------------------------------------------------------
  // Cycle-drain alert config (US26). An SNS configures per-window % thresholds; the
  // recurring `performCycleCheck` then detects per-canister cycle anomalies and, when
  // any tracked canister trips an enabled threshold, submits a single `#Motion`
  // alert proposal naming the offenders (see `checkSnsDrainAlert`). Backend-only
  // like US22–US25 — the SNS sets config by proposal, never the frontend.
  // ---------------------------------------------------------------------------

  // SNS-only execute twin mirroring `snsSetReportConfig`: resolve caller → root,
  // store, then clear the cooldown timestamp so a new config can alert on the
  // very next check.
  public shared ({ caller }) func snsSetDrainAlertConfig(arg : SnsSetDrainAlertConfigArg) : async () {
    let root = requireSnsRoot(await resolveSnsRoot(caller), "snsSetDrainAlertConfig");
    snsDrainAlertConfig.add(root, arg);
    ignore snsLastDrainAlertProposal.delete(root);   // new config → may alert on next check
    log(#info, #sns, "snsSetDrainAlertConfig for root " # root.toText() # ": " # debug_show arg, ?caller);
  };

  public func snsSetDrainAlertConfigValidate(arg : SnsSetDrainAlertConfigArg) : async SnsValidateResult {
    if (arg.weeklyAvgFactorPct == 0 and arg.monthlyAvgFactorPct == 0 and arg.dayOverDayFactorPct == 0) {
      return #Ok("Disable Unicycle cycle-drain alerts for this SNS (all thresholds 0).");
    };
    #Ok(
      "Cycle-drain alerts: file a motion proposal when a tracked canister's daily cycle burn exceeds "
      # Nat.toText(arg.weeklyAvgFactorPct) # "% of its 7-day average, "
      # Nat.toText(arg.monthlyAvgFactorPct) # "% of its 30-day average, or "
      # Nat.toText(arg.dayOverDayFactorPct) # "% of the previous day (a 0 disables that check). "
      # "At most one alert per " # Nat.toText(arg.alertCooldownDays) # " day(s)."
    );
  };

  // The drain-alert config an SNS has set (US26), keyed to the SNS root. An update
  // method (not `query`) so a cache miss triggers the live registry refresh in
  // `resolveSnsRoot`, mirroring `getSnsReportConfig`.
  public func getSnsDrainAlertConfig(governance : Principal) : async ?SnsSetDrainAlertConfigArg {
    switch (await resolveSnsRoot(governance)) {
      case null { null };
      case (?root) { snsDrainAlertConfig.get(root) };
    };
  };

  // Shared core for submitting a proposal on an SNS's behalf (US22/US23). Builds
  // that SNS's governance `manage_neuron` → `MakeProposal` call through the given
  // hotkeyed neuron and maps the response. The governance actor is built inline
  // (the governance canister varies per SNS). Callers supply the `action` — a
  // `#Motion` for US22's test path, an `#AddGenericNervousSystemFunction` for
  // US23's setup. `url` points every Unicycle proposal at that SNS's public
  // Unicycle page, resolved through the `snsRootByGovernance` registry cache. A
  // governance missing from that cache (never refreshed, or an SNS the registry
  // does not list) falls back to the empty string governance has always
  // accepted — every caller here reached us via `resolveSnsRoot` or a fan-out
  // over the cache itself, so the miss is defensive rather than expected.
  // Governance accepts the call only if the backend is a hotkey on the neuron; a
  // governance `#Error` and an unreachable governance both surface as `#err` —
  // the error path is the proof the hotkey matters.
  func submitSnsProposal(
    governance : Principal,
    neuronId : Blob,
    title : Text,
    summary : Text,
    action : Types.SnsAction,
  ) : async Result.Result<Nat, Text> {
    let gov : actor {
      manage_neuron : shared Types.SnsManageNeuron -> async Types.SnsManageNeuronResponse;
    } = actor (governance.toText());
    let url = switch (snsRootByGovernance.get(governance)) {
      case (?root) { Report.snsPageUrl(root) };
      case null { "" };
    };
    try {
      let response = await gov.manage_neuron({
        subaccount = neuronId;
        command = ?#MakeProposal({ title; url; summary; action = ?action });
      });
      switch (response.command) {
        case (?#MakeProposal({ proposal_id = ?{ id } })) { #ok(id.toNat()) };
        case (?#MakeProposal({ proposal_id = null })) {
          #err("proposal accepted but no id returned");
        };
        case (?#Error({ error_message })) { #err("governance error: " # error_message) };
        case (_) { #err("unexpected manage_neuron response") };
      };
    } catch (e) {
      #err("governance unreachable: " # e.message());
    };
  };

  // Submit a Motion proposal on an SNS's behalf (US22). Resolves the governance
  // principal → SNS root (US21 map) only to fetch the root-keyed neuron, then
  // delegates to `submitSnsProposal` with a `#Motion` action (`motion_text =
  // summary`). The unrecognized-SNS and not-configured `#err`s live here.
  func submitSnsMotionProposal(governance : Principal, title : Text, summary : Text) : async Result.Result<Nat, Text> {
    let root = switch (await resolveSnsRoot(governance)) {
      case (?r) r;
      case null { return #err("caller is not a recognized SNS") };
    };
    let neuronId = switch (snsProposalNeuron.get(root)) {
      case (?n) n;
      case null { return #err("no proposal neuron configured for this SNS") };
    };
    await submitSnsProposal(governance, neuronId, title, summary, #Motion({ motion_text = summary }));
  };

  // ---------------------------------------------------------------------------
  // One-time SNS setup (US23). A single `snsSetup` custom function fans out one
  // `AddGenericNervousSystemFunction` proposal per existing Unicycle twin so the
  // SNS can invoke them all by proposal — onboarding becomes one click after the
  // SNS manually registers `snsSetup` itself (the unavoidable bootstrap). The
  // arg also carries the proposal neuron, which `snsSetup` records (US22 store)
  // before submitting — breaking the chicken-and-egg that `snsSetProposalNeuron`
  // is itself an unregistered generic function at setup time.
  // ---------------------------------------------------------------------------

  // The Unicycle twins registered by `snsSetup`, in a stable order (US24–US26
  // append their config twins here as they land). `snsSetup` itself is NOT in
  // this list — it is the manually-registered bootstrap and must not
  // re-register itself.
  // `transient` (not persisted): a compile-time constant that re-evaluates from
  // source on every upgrade, so registry edits always take effect. (An earlier
  // version wrongly persisted it; a one-time migration dropped that stale copy.)
  transient let snsFunctionSpecs : [Types.SnsFunctionSpec] = [
    { name = "Unicycle: Withdraw"; description = "Withdraw ICP/tcycles from the SNS's Unicycle subaccount."; target = "snsWithdraw"; validator = "snsWithdrawValidate" },
    { name = "Unicycle: Track Canister"; description = "Register or update a tracked canister's top-up config."; target = "snsUpsertCanister"; validator = "snsUpsertCanisterValidate" },
    { name = "Unicycle: Set Canister Suspended"; description = "Suspend or resume automatic top-ups for a tracked canister."; target = "snsSetCanisterSuspended"; validator = "snsSetCanisterSuspendedValidate" },
    { name = "Unicycle: Remove Canister"; description = "Stop tracking a canister."; target = "snsRemoveCanister"; validator = "snsRemoveCanisterValidate" },
    { name = "Unicycle: Record Cycles Now"; description = "Record a cycle reading now for a tracked canister."; target = "snsRecordCyclesNow"; validator = "snsRecordCyclesNowValidate" },
    { name = "Unicycle: Set Proposal Neuron"; description = "Set the neuron Unicycle uses to submit proposals for this SNS."; target = "snsSetProposalNeuron"; validator = "snsSetProposalNeuronValidate" },
    { name = "Unicycle: Set Deposit Auto-Top-Up"; description = "Configure automatic SNS treasury → Unicycle ICP deposits (min balance, deposit amount, report toggle)."; target = "snsSetDepositConfig"; validator = "snsSetDepositConfigValidate" },
    { name = "Unicycle: Set Cycle Report Cadence"; description = "Configure recurring cycle-usage report proposals (cadence in days; 0 disables)."; target = "snsSetReportConfig"; validator = "snsSetReportConfigValidate" },
    { name = "Unicycle: Set Cycle Drain Alerts"; description = "Configure cycle-drain alert proposals (per-window % thresholds; 0 disables a check; cooldown in days)."; target = "snsSetDrainAlertConfig"; validator = "snsSetDrainAlertConfigValidate" },
    // US27/US28 — admin grant/revoke, appended at the END so existing functions'
    // `baseFunctionId + i` ids stay stable.
    { name = "Unicycle: Grant Admin"; description = "Grant a principal admin access to manage this SNS's Unicycle fleet from the frontend."; target = "snsGrantAdmin"; validator = "snsGrantAdminValidate" },
    { name = "Unicycle: Revoke Admin"; description = "Revoke a principal's Unicycle admin access for this SNS."; target = "snsRevokeAdmin"; validator = "snsRevokeAdminValidate" },
    { name = "Unicycle: Set Withdraw Destination"; description = "Set the destination account for non-ICP (ICRC) token withdrawals; ICP always returns to the SNS treasury."; target = "snsSetWithdrawDestination"; validator = "snsSetWithdrawDestinationValidate" },
    { name = "Unicycle: Deregister"; description = "Offboard this SNS from Unicycle: withdraw all Unicycle-held funds to the SNS, remove every Unicycle custom function, and erase all Unicycle configuration for this SNS."; target = "snsDeregister"; validator = "snsDeregisterValidate" },
  ];

  // Build the AddGenericNervousSystemFunction proposal for one Unicycle twin and
  // submit it through the hotkeyed neuron (US23). Summary is plain text — no
  // backend formatting (US20).
  func submitSnsAddFunctionProposal(
    governance : Principal,
    neuronId : Blob,
    fn : Types.SnsNervousSystemFunction,
  ) : async Result.Result<Nat, Text> {
    await submitSnsProposal(
      governance,
      neuronId,
      "Register Unicycle function: " # fn.name,
      "Registers the Unicycle \"" # fn.name # "\" custom function on this SNS so it can be invoked by proposal.",
      #AddGenericNervousSystemFunction(fn),
    );
  };

  // Thin wrapper supplying the `#TransferSnsTreasuryFunds` action (US24) — the
  // `manage_neuron` call and response mapping stay in the single `submitSnsProposal`
  // core. Used by `checkSnsDeposit` for the automatic deposit top-up.
  func submitSnsTreasuryTransferProposal(
    governance : Principal,
    neuronId : Blob,
    title : Text,
    summary : Text,
    transfer : Types.SnsTransferTreasuryFunds,
  ) : async Result.Result<Nat, Text> {
    await submitSnsProposal(governance, neuronId, title, summary, #TransferSnsTreasuryFunds(transfer));
  };

  // Core of US23 setup, shared by the `snsSetup` twin and `adminSnsSetup`.
  // Records the proposal neuron (US22 store) then walks `snsFunctionSpecs`,
  // submitting one registration proposal per twin with id `baseFunctionId + i`
  // (both target and validator are this backend). Best-effort: each
  // `manage_neuron` call is already committed on governance once it returns, so a
  // later failure cannot roll back earlier ones — per-function outcomes are
  // returned for inspection rather than trapping mid-walk.
  func runSnsSetup(
    governance : Principal,
    root : Principal,
    neuronId : Blob,
    baseFunctionId : Nat64,
  ) : async [SnsFunctionRegistration] {
    snsProposalNeuron.add(root, neuronId);
    let backendId = Principal.fromActor(self);
    let regs = List.empty<SnsFunctionRegistration>();
    var i : Nat = 0;
    for (spec in snsFunctionSpecs.vals()) {
      let functionId = baseFunctionId + Nat64.fromNat(i);
      let fn : Types.SnsNervousSystemFunction = {
        id = functionId;
        name = spec.name;
        description = ?spec.description;
        function_type = ?#GenericNervousSystemFunction({
          target_canister_id = ?backendId;
          target_method_name = ?spec.target;
          validator_canister_id = ?backendId;
          validator_method_name = ?spec.validator;
          topic = ?#ApplicationBusinessLogic;
        });
      };
      let result = await submitSnsAddFunctionProposal(governance, neuronId, fn);
      regs.add({ method = spec.target; functionId; result });
      i += 1;
    };
    regs.toArray();
  };

  // The Unicycle methods a deregister removes from an SNS: every twin target
  // (which now includes `snsDeregister` itself) plus the manually-registered
  // `snsSetup` bootstrap. Derived from `snsFunctionSpecs` so it tracks the twin
  // list automatically.
  let knownUnicycleMethods : [Text] =
    Array.concat(Array.map<Types.SnsFunctionSpec, Text>(snsFunctionSpecs, func(s) { s.target }), ["snsSetup"]);

  // Submit a RemoveGenericNervousSystemFunction proposal (deregister) through the
  // hotkeyed neuron — the teardown mirror of submitSnsAddFunctionProposal.
  func submitSnsRemoveFunctionProposal(
    governance : Principal,
    neuronId : Blob,
    functionId : Nat64,
  ) : async Result.Result<Nat, Text> {
    await submitSnsProposal(
      governance,
      neuronId,
      "Remove Unicycle function #" # functionId.toText(),
      "Removes the Unicycle custom function (id " # functionId.toText() # ") from this SNS as part of Unicycle deregistration.",
      #RemoveGenericNervousSystemFunction(functionId),
    );
  };

  // Drain one token's full deposit-subaccount balance for an SNS to its resolved
  // withdraw destination (ICP → treasury; non-ICP → configured/default, burn-
  // guarded). Best-effort: returns a per-token outcome and never traps.
  func drainSnsToken(governance : Principal, root : Principal, token : Token) : async Types.SnsWithdrawOutcome {
    let balance = switch (token) {
      case (#ICP) { await icpBalanceOf(root) };
      case (#TCYCLES) { await tcyclesBalanceOf(root) };
    };
    let fee = switch (token) { case (#ICP) { icpLedgerFee() }; case (#TCYCLES) { tcyclesLedgerFee() } };
    switch (SnsDeregister.drainAmount(balance, fee)) {
      case null { { token; amount = 0; result = #err("no spendable balance") } };
      case (?amount) {
        let dest = SnsWithdraw.resolveDestination(token, snsWithdrawDestination.get(root), governance);
        // ICP is provably never a minting account, so it skips the burn query.
        let burns = switch (token) {
          case (#ICP) { false };
          case (_) {
            let ledger : ICRC1.Self = actor (Tokens.ledgerCanisterId(token).toText());
            let minting = try { await ledger.icrc1_minting_account() } catch (_) { null };
            SnsWithdraw.isMintingAccount(dest, minting);
          };
        };
        if (burns) {
          { token; amount; result = #err("destination is the ledger minting (burn) account; set a withdraw destination before deregistering") };
        } else {
          switch (await doWithdrawTransfer(root, dest, root, token, amount)) {
            case (#ok blockIndex) { { token; amount; result = #ok blockIndex } };
            case (#err e) { { token; amount; result = #err(debug_show e) } };
          };
        };
      };
    };
  };

  // Erase every per-SNS map entry for a root (full teardown). Tracked canisters
  // (and their shared cycle history / top-up history) go through the same
  // removeTrackedEntry snsRemoveCanister uses, so shared-reading cleanup stays
  // consistent. The governance→root cache entry is dropped too; it repopulates
  // from the live registry on the SNS's next call.
  func clearSnsState(governance : Principal, root : Principal) {
    switch (tracked.get(root)) {
      case null {};
      case (?canisters) {
        // Snapshot ids before mutating (removeTrackedEntry deletes from this map).
        let ids = List.empty<Principal>();
        for (canisterId in canisters.keys()) { ids.add(canisterId) };
        for (canisterId in ids.values()) { removeTrackedEntry(root, canisterId) };
      };
    };
    ignore tracked.delete(root);
    ignore topUpHistory.delete(root);
    ignore topUpsInFlight.delete(root);
    ignore snsProposalNeuron.delete(root);
    ignore snsAdmins.delete(root);
    ignore snsDepositConfig.delete(root);
    ignore snsWithdrawDestination.delete(root);
    ignore snsLastDepositProposal.delete(root);
    ignore snsReportConfig.delete(root);
    ignore snsLastReportProposal.delete(root);
    ignore snsDrainAlertConfig.delete(root);
    ignore snsLastDrainAlertProposal.delete(root);
    ignore balanceEvents.delete(root);
    ignore snsRootByGovernance.delete(governance);
  };

  // Shared deregister engine (the inverse of runSnsSetup): drain all tokens,
  // remove all Unicycle custom functions, then clear all SNS state. Best-effort
  // on withdraws and removals — per-item outcomes are collected rather than
  // trapping, so one stuck token or governance hiccup cannot leave the SNS
  // half-offboarded. Order matters: withdraw (uses the destination) and remove
  // (uses the neuron) both run BEFORE clearSnsState wipes those maps.
  func runSnsDeregister(governance : Principal, root : Principal) : async Types.SnsDeregisterReport {
    let withdrawals = List.empty<Types.SnsWithdrawOutcome>();
    for (token in ([#ICP, #TCYCLES] : [Token]).vals()) {
      withdrawals.add(await drainSnsToken(governance, root, token));
    };

    let removedFunctions = List.empty<Types.SnsFunctionRemoval>();
    switch (snsProposalNeuron.get(root)) {
      case null {
        // No hotkeyed neuron recorded → nothing to submit removals through.
      };
      case (?neuron) {
        let gov : actor {
          list_nervous_system_functions : shared () -> async Types.SnsListFunctionsResponse;
        } = actor (governance.toText());
        let listed = try { (await gov.list_nervous_system_functions()).functions }
          catch (_) { [] : [Types.SnsNervousSystemFunction] };
        let matches = SnsDeregister.functionsToRemove(listed, Principal.fromActor(self), knownUnicycleMethods);
        for ((id, method) in matches.vals()) {
          let result = await submitSnsRemoveFunctionProposal(governance, neuron, id);
          removedFunctions.add({ functionId = id; method; result });
        };
      };
    };

    clearSnsState(governance, root);

    {
      withdrawals = withdrawals.toArray();
      removedFunctions = removedFunctions.toArray();
      clearedConfig = true;
    };
  };

  // SNS-only execute twin (US23). Resolves the governance caller → SNS root
  // (US21), records the proposal neuron from the arg (US22 store), then submits
  // the registration proposals. Traps only on *systemic* failure (nothing
  // submitted) so a genuinely-failed setup fails the proposal; a partial success
  // reports success, with per-function outcomes inspectable via `adminSnsSetup`.
  public shared ({ caller }) func snsSetup(arg : SnsSetupArg) : async () {
    let root = requireSnsRoot(await resolveSnsRoot(caller), "snsSetup");
    if (arg.neuronId.size() != 32) { Runtime.trap("snsSetup: neuronId must be 32 bytes") };
    let regs = await runSnsSetup(caller, root, arg.neuronId, arg.baseFunctionId);
    var anyOk = false;
    for (r in regs.vals()) {
      switch (r.result) { case (#ok _) { anyOk := true }; case (#err _) {} };
    };
    if (not anyOk) {
      Runtime.trap("snsSetup: no registration proposals submitted (neuron not hotkeyed / governance unreachable)");
    };
    log(#info, #sns, "snsSetup for root " # root.toText(), ?caller);
  };

  // Pure payload validation for `snsSetup` (no caller). Echoes the id range so
  // voters see exactly which functions will be registered; rejects a base in the
  // reserved native range (< 1000) and a non-32-byte neuron.
  public func snsSetupValidate(arg : SnsSetupArg) : async SnsValidateResult {
    if (arg.neuronId.size() != 32) return #Err("neuronId must be 32 bytes");
    if (arg.baseFunctionId < 1000) return #Err("baseFunctionId must be >= 1000");
    let count = snsFunctionSpecs.size();
    let lastId = arg.baseFunctionId + Nat64.fromNat(count) - 1;
    #Ok(
      "Register " # count.toText() # " Unicycle custom functions (ids "
      # arg.baseFunctionId.toText() # "–" # lastId.toText()
      # ") on this SNS and set the proposal-submission neuron."
    );
  };

  // SNS-only execute twin: the inverse of snsSetup. Resolves governance → root,
  // runs the shared engine (withdraw all funds → remove all Unicycle functions →
  // clear all SNS state), then logs. Returns () like the other twins; use
  // adminSnsDeregister for the structured report.
  public shared ({ caller }) func snsDeregister(_arg : SnsDeregisterArg) : async () {
    let root = requireSnsRoot(await resolveSnsRoot(caller), "snsDeregister");
    let report = await runSnsDeregister(caller, root);
    log(
      #info,
      #sns,
      "snsDeregister for root " # root.toText()
      # ": withdrawals=" # report.withdrawals.size().toText()
      # " removals=" # report.removedFunctions.size().toText(),
      ?caller,
    );
  };

  // Pure payload validation for snsDeregister (no caller). Spells out the
  // consequences so voters understand this is an irreversible offboarding.
  public func snsDeregisterValidate(_arg : SnsDeregisterArg) : async SnsValidateResult {
    #Ok(
      "Offboard this SNS from Unicycle: withdraw all ICP (to the treasury) and TCYCLES "
      # "(to the configured destination or the treasury) held for this SNS, submit proposals "
      # "to remove every Unicycle custom function, and erase all Unicycle configuration and "
      # "tracked canisters for this SNS. Irreversible without re-onboarding."
    );
  };

  // ---------------------------------------------------------------------------
  // Automatic deposit top-up check (US24). Run for each configured SNS on the
  // recurring `performCycleCheck`: read the SNS's Unicycle ICP deposit-subaccount
  // balance and, when it is below the configured minimum, submit one
  // `TransferSnsTreasuryFunds` proposal moving the configured amount from the SNS
  // treasury into that subaccount — optionally embedding a cycle-usage report.
  // ---------------------------------------------------------------------------

  // Cycle-usage report engine (US25). Gathers this root's readings, top-ups and
  // nicknames from `tracked` then delegates to the pure Report pair. `windowStart`
  // comes from the caller's resolver — the cadence and deposit reports measure
  // different periods.
  func buildCycleUsageReport(root : Principal, windowStart : Nat) : Text {
    let inputs = List.empty<Report.CanisterInput>();
    switch (tracked.get(root)) {
      case null {};
      case (?userMap) {
        for ((canisterId, cfg) in userMap.entries()) {
          inputs.add({
            canisterId;
            nickname = cfg.nickname;
            readings = readingsFor(canisterId);
            topUps = topUpsFor(root, canisterId);
          });
        };
      };
    };
    Report.build(Report.aggregate(inputs.toArray(), windowStart, Int.abs(Time.now())), root);
  };

  // Per-SNS check core, shared by the timer fan-out and `adminSnsRunDepositCheck`.
  // Reuses `icpBalanceOf(root)` (reads the US21 deposit subaccount on the ICP
  // ledger) and `Subaccount.ofPrincipal(root)` for the transfer destination — the
  // exact account `getSnsDepositAccount` returns. Skips (with a reason) when
  // disabled, in cooldown, above threshold, or missing a proposal neuron; on a
  // submitted proposal it records the cooldown timestamp.
  func checkSnsDeposit(governance : Principal, root : Principal, cfg : SnsSetDepositConfigArg) : async SnsDepositCheckOutcome {
    let mk = func(bal : Nat, action : SnsDepositAction) : SnsDepositCheckOutcome {
      { governance; root; balanceE8s = bal; minBalanceE8s = cfg.minBalanceE8s; depositAmountE8s = cfg.depositAmountE8s; action };
    };
    if (cfg.minBalanceE8s == 0) return mk(0, #skippedDisabled);
    switch (snsLastDepositProposal.get(root)) {
      case (?t) { if ((Int.abs(Time.now()) - t : Nat) < tunable(DEPOSIT_PROPOSAL_COOLDOWN_NS)) return mk(0, #skippedCooldown) };
      case null {};
    };
    let bal = await icpBalanceOf(root);
    if (bal >= cfg.minBalanceE8s) return mk(bal, #skippedAboveThreshold);
    let neuronId = switch (snsProposalNeuron.get(root)) { case (?n) n; case null { return mk(bal, #skippedNoNeuron) } };
    var summary = "The SNS's Unicycle ICP deposit balance " # NumFmt.icpE8s(bal)
      # " is below the configured minimum " # NumFmt.icpE8s(cfg.minBalanceE8s)
      # ". This proposal transfers " # NumFmt.icpE8s(cfg.depositAmountE8s)
      # " from the SNS treasury into the SNS's Unicycle deposit subaccount.";
    // Deltas since the last funding request, capped at 30 days. Read before the
    // submit below stamps a fresh timestamp.
    if (cfg.includeReport) {
      let windowStart = Report.depositWindowStart(snsLastDepositProposal.get(root), Int.abs(Time.now()));
      summary #= "\n\n" # buildCycleUsageReport(root, windowStart);
    };
    let transfer : Types.SnsTransferTreasuryFunds = {
      from_treasury = 1;        // ICP treasury (verified against the live candid)
      to_principal = ?Principal.fromActor(self);
      to_subaccount = ?{ subaccount = Subaccount.ofPrincipal(root) };
      memo = null;
      amount_e8s = Nat64.fromNat(cfg.depositAmountE8s);
    };
    // ASYNC-1: claim the per-root guard synchronously before the submit await so
    // a concurrent run for this root can't also submit a duplicate proposal.
    if (snsCheckInFlight.contains(root)) return mk(bal, #skippedCooldown);
    snsCheckInFlight.add(root);
    switch (await submitSnsTreasuryTransferProposal(governance, neuronId, "Unicycle: top up SNS deposit", summary, transfer)) {
      case (#ok id) {
        snsLastDepositProposal.add(root, Int.abs(Time.now()));
        ignore snsCheckInFlight.delete(root);
        log(#info, #sns, "deposit proposal " # id.toText() # " submitted for root " # root.toText(), null);
        mk(bal, #submitted(id));
      };
      case (#err e) {
        ignore snsCheckInFlight.delete(root);
        log(#error, #sns, "deposit proposal failed for root " # root.toText() # ": " # e, null);
        mk(bal, #failed(e));
      };
    };
  };

  // Timer fan-out (US24): snapshot `(governance, root, cfg)` for every configured
  // SNS BEFORE any await — iterating the mutable `snsRootByGovernance` /
  // `snsDepositConfig` maps across an await is unsafe (a parallel
  // `snsSetDepositConfig` could mutate them mid-sweep) — then check each. Wired
  // into `performCycleCheck` alongside `runTopUps` / `runHarvest` / `runLpDrain`.
  func runSnsDepositChecks() : async () {
    let jobs = List.empty<(Principal, Principal, SnsSetDepositConfigArg)>();
    for ((governance, root) in snsRootByGovernance.entries()) {
      switch (snsDepositConfig.get(root)) {
        case (?cfg) { jobs.add((governance, root, cfg)) };
        case null {};
      };
    };
    for ((governance, root, cfg) in jobs.values()) {
      ignore (await checkSnsDeposit(governance, root, cfg));
    };
  };

  // ---------------------------------------------------------------------------
  // Automatic cycle-usage report check (US25). Run for each configured SNS on the
  // recurring `performCycleCheck`: when a report is due per the configured cadence,
  // submit one `#Motion` proposal whose body is `buildCycleUsageReport(root)`.
  // The cadence is the only frequency guard (no separate cooldown). An empty
  // fleet still fires — the engine renders the one-line "no tracked canisters"
  // body and the motion is still submitted (an opt-in recurring heartbeat).
  // ---------------------------------------------------------------------------

  // Per-SNS check core, shared by the timer fan-out and `adminSnsRunReportCheck`.
  // Mirrors `checkSnsDeposit` but gates on the cadence and submits a `#Motion`.
  // On a submitted proposal it stamps the cadence timestamp.
  func checkSnsReport(governance : Principal, root : Principal, cfg : SnsSetReportConfigArg) : async SnsReportCheckOutcome {
    let trackedCount = switch (tracked.get(root)) { case (?m) m.size(); case null 0 };
    let mk = func(action : SnsReportAction) : SnsReportCheckOutcome {
      { governance; root; cadenceDays = cfg.cadenceDays; trackedCount; action };
    };
    if (cfg.cadenceDays == 0) return mk(#skippedDisabled);
    switch (snsLastReportProposal.get(root)) {
      case (?t) { if ((Int.abs(Time.now()) - t : Nat) < cfg.cadenceDays * Durations.DAY_NS) return mk(#skippedNotDue) };
      case null {};
    };
    let neuronId = switch (snsProposalNeuron.get(root)) { case (?n) n; case null { return mk(#skippedNoNeuron) } };
    // Deltas since the last report motion; 7 days when this is the first.
    let windowStart = Report.cadenceWindowStart(snsLastReportProposal.get(root), Int.abs(Time.now()));
    let summary = buildCycleUsageReport(root, windowStart);
    // ASYNC-1: per-root guard before the submit await (see checkSnsDeposit).
    if (snsCheckInFlight.contains(root)) return mk(#skippedNotDue);
    snsCheckInFlight.add(root);
    switch (await submitSnsProposal(governance, neuronId, "Unicycle: cycle usage report", summary, #Motion({ motion_text = summary }))) {
      case (#ok id) {
        snsLastReportProposal.add(root, Int.abs(Time.now()));
        ignore snsCheckInFlight.delete(root);
        log(#info, #sns, "report proposal " # id.toText() # " submitted for root " # root.toText(), null);
        mk(#submitted(id));
      };
      case (#err e) {
        ignore snsCheckInFlight.delete(root);
        log(#error, #sns, "report proposal failed for root " # root.toText() # ": " # e, null);
        mk(#failed(e));
      };
    };
  };

  // Timer fan-out (US25): snapshot `(governance, root, cfg)` for every configured
  // SNS BEFORE any await — iterating the mutable `snsRootByGovernance` /
  // `snsReportConfig` maps across an await is unsafe — then check each. Wired into
  // `performCycleCheck` immediately after `runSnsDepositChecks`.
  func runSnsReportChecks() : async () {
    let jobs = List.empty<(Principal, Principal, SnsSetReportConfigArg)>();
    for ((governance, root) in snsRootByGovernance.entries()) {
      switch (snsReportConfig.get(root)) {
        case (?cfg) { jobs.add((governance, root, cfg)) };
        case null {};
      };
    };
    for ((governance, root, cfg) in jobs.values()) {
      ignore (await checkSnsReport(governance, root, cfg));
    };
  };

  // ---------------------------------------------------------------------------
  // Automatic cycle-drain alert check (US26). Run for each configured SNS on the
  // recurring `performCycleCheck`: per tracked canister compute the most recent day's
  // cycle burn and compare it against three configurable baselines — the 7-day and
  // 30-day average daily burn and the previous day's burn — firing one `#Motion`
  // alert proposal naming every canister that tripped an enabled threshold. The
  // detection is pure integer arithmetic over `cycleHistory` (US10), reusing the
  // US25 readings helpers. Backend-only like US22–US25.
  // ---------------------------------------------------------------------------

  func detectDrainTriggers(root : Principal, cfg : SnsSetDrainAlertConfigArg) : [SnsDrainTrigger] {
    let pairs = List.empty<(Principal, [CycleReading])>();
    switch (tracked.get(root)) {
      case null {};
      case (?userMap) { for ((canisterId, _cfg) in userMap.entries()) { pairs.add((canisterId, readingsFor(canisterId))) } };
    };
    DrainDetection.detectTriggers(pairs.toArray(), Int.abs(Time.now()), cfg);
  };

  // Per-SNS check core, shared by the timer fan-out and `adminSnsRunDrainAlertCheck`.
  // Mirrors `checkSnsReport` but gates on detection results and the cooldown. On a
  // submitted proposal it stamps the cooldown timestamp.
  func checkSnsDrainAlert(governance : Principal, root : Principal, cfg : SnsSetDrainAlertConfigArg) : async SnsDrainAlertCheckOutcome {
    let trackedCount = switch (tracked.get(root)) { case (?m) m.size(); case null 0 };
    let mk = func(triggers : [SnsDrainTrigger], action : SnsDrainAlertAction) : SnsDrainAlertCheckOutcome {
      { governance; root; trackedCount; triggers; action };
    };
    if (cfg.weeklyAvgFactorPct == 0 and cfg.monthlyAvgFactorPct == 0 and cfg.dayOverDayFactorPct == 0) {
      return mk([], #skippedDisabled);
    };
    switch (snsLastDrainAlertProposal.get(root)) {
      case (?t) { if (cfg.alertCooldownDays > 0 and (Int.abs(Time.now()) - t : Nat) < cfg.alertCooldownDays * Durations.DAY_NS) { return mk([], #skippedCooldown) } };
      case null {};
    };
    let triggers = detectDrainTriggers(root, cfg);   // pure, no await
    if (triggers.size() == 0) return mk([], #skippedNoAnomaly);
    let neuronId = switch (snsProposalNeuron.get(root)) { case (?n) n; case null { return mk(triggers, #skippedNoNeuron) } };
    let summary = DrainDetection.buildDrainAlertReport(triggers);
    // ASYNC-1: per-root guard before the submit await (see checkSnsDeposit).
    if (snsCheckInFlight.contains(root)) return mk(triggers, #skippedCooldown);
    snsCheckInFlight.add(root);
    switch (await submitSnsProposal(governance, neuronId, "Unicycle: cycle drain alert", summary, #Motion({ motion_text = summary }))) {
      case (#ok id) {
        snsLastDrainAlertProposal.add(root, Int.abs(Time.now()));
        ignore snsCheckInFlight.delete(root);
        log(#info, #sns, "drain alert proposal " # id.toText() # " submitted for root " # root.toText(), null);
        mk(triggers, #submitted(id));
      };
      case (#err e) {
        ignore snsCheckInFlight.delete(root);
        log(#error, #sns, "drain alert proposal failed for root " # root.toText() # ": " # e, null);
        mk(triggers, #failed(e));
      };
    };
  };

  // Timer fan-out (US26): snapshot `(governance, root, cfg)` for every configured
  // SNS BEFORE any await — iterating the mutable `snsRootByGovernance` /
  // `snsDrainAlertConfig` maps across an await is unsafe — then check each. Wired
  // into `performCycleCheck` immediately after `runSnsReportChecks`.
  func runSnsDrainAlertChecks() : async () {
    let jobs = List.empty<(Principal, Principal, SnsSetDrainAlertConfigArg)>();
    for ((governance, root) in snsRootByGovernance.entries()) {
      switch (snsDrainAlertConfig.get(root)) {
        case (?cfg) { jobs.add((governance, root, cfg)) };
        case null {};
      };
    };
    for ((governance, root, cfg) in jobs.values()) {
      ignore (await checkSnsDrainAlert(governance, root, cfg));
    };
  };

  // ---------------------------------------------------------------------------
  // Admin gating helpers + methods (US29).
  // ---------------------------------------------------------------------------

  func isAdmin(p : Principal) : Bool {
    if (p.isAnonymous()) return false;
    if (admins.contains(p)) return true;
    for (c in cachedControllers.vals()) {
      if (Principal.equal(c, p)) return true;
    };
    false;
  };

  // Queries the IC mgmt canister for this backend's controllers and caches the
  // result. canister_info is a public update method on aaaaa-aa — any canister
  // can call it on its own ID. Fired by a 0-delay timer at every install/upgrade
  // (see bottom of actor); errors are swallowed because there's no caller to
  // surface them to. If a startup refresh fails the cache stays empty until the
  // next upgrade — reinstall to recover.
  func refreshControllers() : async () {
    try {
      let info = await mgmt.canister_info({
        canister_id = Principal.fromActor(self);
        num_requested_changes = ?0;
      });
      cachedControllers := info.controllers;
    } catch (_) {};
  };

  public shared query ({ caller }) func amIAdmin() : async Bool {
    isAdmin(caller);
  };

  public query func getCachedControllers() : async [Principal] {
    cachedControllers;
  };

  public query func getAdmins() : async [Principal] {
    admins.values().toArray();
  };

  public shared ({ caller }) func addAdmin(p : Principal) : async Result.Result<(), AdminError> {
    if (caller.isAnonymous()) return #err(#anonymous);
    if (not isAdmin(caller)) return #err(#notAdmin);
    admins.add(p);
    log(#info, #admin, "addAdmin " # p.toText(), ?caller);
    #ok();
  };

  public shared ({ caller }) func removeAdmin(p : Principal) : async Result.Result<(), AdminError> {
    if (caller.isAnonymous()) return #err(#anonymous);
    if (not isAdmin(caller)) return #err(#notAdmin);
    ignore admins.delete(p);
    log(#info, #admin, "removeAdmin " # p.toText(), ?caller);
    #ok();
  };

  // Designate the primary admin whose deposit subaccount funds the service
  // canisters and receives redirected fees (US17). The target must already be
  // an admin — a non-admin target reuses `#notAdmin` rather than adding a new
  // error variant. Call again with a different admin principal to change it.
  public shared ({ caller }) func setPrimaryAdmin(p : Principal) : async Result.Result<(), AdminError> {
    if (caller.isAnonymous()) return #err(#anonymous);
    if (not isAdmin(caller)) return #err(#notAdmin);
    if (not isAdmin(p)) return #err(#notAdmin);   // target must already be an admin
    primaryAdmin := ?p;
    log(#info, #admin, "setPrimaryAdmin " # p.toText(), ?caller);
    #ok();
  };

  public query func getPrimaryAdmin() : async ?Principal {
    primaryAdmin;
  };

  // Re-point the ICPSwap pool used by US12 without a redeploy (US29). Admin-gated
  // like every admin* method; accepts any principal (a mis-set pool is recoverable
  // by calling this again). The live value is read back via getIcpSwapPool.
  public shared ({ caller }) func setIcpSwapPool(p : Principal) : async Result.Result<(), AdminError> {
    if (caller.isAnonymous()) return #err(#anonymous);
    if (not isAdmin(caller)) return #err(#notAdmin);
    swapPoolId := p;
    log(#info, #admin, "setIcpSwapPool " # p.toText(), ?caller);
    #ok();
  };

  // Re-point the blackhole canister used for cycle-balance reads without a
  // redeploy. Admin-gated like setIcpSwapPool; accepts any principal (a mis-set
  // blackhole is recoverable by calling this again). The live value is read back
  // via getBlackholeCanister.
  public shared ({ caller }) func setBlackholeCanister(p : Principal) : async Result.Result<(), AdminError> {
    if (caller.isAnonymous()) return #err(#anonymous);
    if (not isAdmin(caller)) return #err(#notAdmin);
    blackholeId := p;
    log(#info, #admin, "setBlackholeCanister " # p.toText(), ?caller);
    #ok();
  };

  public shared query ({ caller }) func getAdminSettings() : async Result.Result<AdminSettings, AdminError> {
    if (caller.isAnonymous()) return #err(#anonymous);
    if (not isAdmin(caller)) return #err(#notAdmin);
    #ok(settings);
  };

  public shared ({ caller }) func updateAdminSettings(
    next : AdminSettings
  ) : async Result.Result<(), UpdateAdminSettingsError> {
    if (caller.isAnonymous()) return #err(#anonymous);
    if (not isAdmin(caller)) return #err(#notAdmin);
    switch (Settings.validate(next)) { case (#err e) { return #err(e) }; case (#ok) {} };
    let intervalChanged = next.cycleCheckIntervalSeconds != settings.cycleCheckIntervalSeconds;
    log(#info, #admin, "updateAdminSettings " # debug_show settings # " -> " # debug_show next, ?caller);
    settings := next;
    if (intervalChanged) {
      Timer.cancelTimer(cycleCheckTimerId);
      cycleCheckTimerId := Timer.recurringTimer<system>(
        #seconds(settings.cycleCheckIntervalSeconds),
        performCycleCheck,
      );
    };
    #ok();
  };

  // Runtime tunables (MIG-3). Separate from `updateAdminSettings` because these
  // are compiled constants with an override map, not fields on AdminSettings —
  // see the tunables block near the top of the actor for why they cannot be.
  public shared query ({ caller }) func adminListTunables() : async Result.Result<[TunableInfo], AdminError> {
    if (caller.isAnonymous()) return #err(#anonymous);
    if (not isAdmin(caller)) return #err(#notAdmin);
    #ok(TUNABLE_SPECS.map<Tunables.Spec, TunableInfo>(func(s) { Tunables.info(s, tunableOverrides.get(s.key)) }));
  };

  // `null` clears the override, returning the key to its compiled default.
  public shared ({ caller }) func adminSetTunable(key : Text, value : ?Nat) : async Result.Result<(), Text> {
    if (caller.isAnonymous()) return #err("anonymous");
    if (not isAdmin(caller)) return #err("not admin");
    switch (value) {
      case null {
        if (Tunables.find(TUNABLE_SPECS, key) == null) return #err("unknown tunable: " # key);
        ignore tunableOverrides.delete(key);
        log(#info, #admin, "adminSetTunable " # key # " cleared", ?caller);
      };
      case (?v) {
        switch (Tunables.validate(TUNABLE_SPECS, key, v)) {
          case (#err e) { return #err(e) };
          case (#ok _) {};
        };
        tunableOverrides.add(key, v);
        log(#info, #admin, "adminSetTunable " # key # " = " # v.toText(), ?caller);
      };
    };
    #ok();
  };

  // Caps the rows one page request can pull back, bounding the response
  // payload regardless of what the client asks for.
  transient let MAX_PAGE_LIMIT : Nat = 200;

  // Narrow the outer walk when the caller filtered by owner: one submap instead
  // of the whole fleet. Shared by both paged admin queries.
  func ownerScope<V>(m : Map.Map<Principal, V>, owner : ?Principal) : Iter.Iter<(Principal, V)> {
    switch (owner) {
      case null { m.entries() };
      case (?p) {
        switch (m.get(p)) {
          case null { Iter.empty() };
          case (?sub) { Iter.singleton((p, sub)) };
        };
      };
    };
  };

  // Ascending owner principal, then ascending canister principal — `tracked` is
  // a B-tree, so that order is deterministic and stable between calls, which is
  // what makes offset paging coherent.
  public shared query ({ caller }) func adminListTracked(
    arg : AdminPageArg
  ) : async Result.Result<AdminTrackedPage, AdminError> {
    if (caller.isAnonymous()) return #err(#anonymous);
    if (not isAdmin(caller)) return #err(#notAdmin);

    let filter : AdminPage.Filter = { owner = arg.owner; canisterId = arg.canisterId };

    // Two passes over the same order. The first counts the matched set (the
    // page-count denominator); the second materialises only the window, because
    // `latestReading` is a history lookup per row and must not run for rows the
    // caller will never see.
    var total : Nat = 0;
    for ((owner, userMap) in ownerScope(tracked, filter.owner)) {
      for ((canisterId, _config) in userMap.entries()) {
        if (AdminPage.matches(filter, owner, canisterId)) { total += 1 };
      };
    };

    let w = AdminPage.window(total, arg.offset, arg.limit, MAX_PAGE_LIMIT);
    if (w.count == 0) return #ok({ rows = []; total });

    let rows = List.empty<AdminTrackedRow>();
    var seen : Nat = 0;
    label scan for ((owner, userMap) in ownerScope(tracked, filter.owner)) {
      for ((canisterId, config) in userMap.entries()) {
        if (AdminPage.matches(filter, owner, canisterId)) {
          if (seen >= w.start) {
            rows.add({
              owner;
              canisterId;
              config;
              latestReading = History.latestOk(readingsFor(canisterId));
            });
          };
          seen += 1;
          if (rows.size() >= w.count) break scan;
        };
      };
    };
    #ok({ rows = rows.toArray(); total });
  };

  // Newest-first by attemptedAt across the whole matched set. Unlike the tracked
  // walk this cannot page off the map order, so the matched set is collected and
  // sorted before the window is cut — the same work the unpaged version did.
  // Either filter narrows the collection sharply.
  public shared query ({ caller }) func adminListTopUps(
    arg : AdminPageArg
  ) : async Result.Result<AdminTopUpPage, AdminError> {
    if (caller.isAnonymous()) return #err(#anonymous);
    if (not isAdmin(caller)) return #err(#notAdmin);

    let filter : AdminPage.Filter = { owner = arg.owner; canisterId = arg.canisterId };
    let rows = List.empty<AdminTopUpRow>();
    for ((owner, userMap) in ownerScope(topUpHistory, filter.owner)) {
      for ((canisterId, arr) in userMap.entries()) {
        if (AdminPage.matches(filter, owner, canisterId)) {
          for (topUp in arr.vals()) { rows.add({ owner; canisterId; topUp }) };
        };
      };
    };
    // Stored arrays are already newest-first per (owner, canister); a merged
    // sort by attemptedAt descending stitches them into a single timeline.
    let sorted = rows.toArray().sort(
      func(a, b) {
        if (a.topUp.attemptedAt > b.topUp.attemptedAt) #less else if (a.topUp.attemptedAt < b.topUp.attemptedAt) #greater else #equal;
      }
    );
    let total = sorted.size();
    let w = AdminPage.window(total, arg.offset, arg.limit, MAX_PAGE_LIMIT);
    #ok({ rows = sorted.sliceToArray(w.start, w.start + w.count); total });
  };

  public shared query ({ caller }) func adminGetTimerInfo() : async Result.Result<AdminTimerInfo, AdminError> {
    if (caller.isAnonymous()) return #err(#anonymous);
    if (not isAdmin(caller)) return #err(#notAdmin);
    #ok({ cycleCheckIntervalSeconds = settings.cycleCheckIntervalSeconds });
  };

  public shared query ({ caller }) func adminGetMetrics() : async Result.Result<AdminMetrics, AdminError> {
    if (caller.isAnonymous()) return #err(#anonymous);
    if (not isAdmin(caller)) return #err(#notAdmin);

    let (ownersCount, trackedCanistersCount) = trackedCounts();

    var readingsTotal : Nat = 0;
    for ((_canisterId, arr) in cycleHistory.entries()) {
      readingsTotal += arr.size();
    };

    var topUpsTotal : Nat = 0;
    for ((_owner, userMap) in topUpHistory.entries()) {
      for ((_canisterId, arr) in userMap.entries()) {
        topUpsTotal += arr.size();
      };
    };

    var inFlightCount : Nat = 0;
    for ((_owner, set) in topUpsInFlight.entries()) {
      inFlightCount += set.size();
    };

    var balanceEventsTotal : Nat = 0;
    for ((_owner, arr) in balanceEvents.entries()) {
      balanceEventsTotal += arr.size();
    };

    #ok({
      ownersCount;
      trackedCanistersCount;
      readingsTotal;
      topUpsTotal;
      inFlightCount;
      serviceCyclesBalance = Cycles.balance();
      memorySizeBytes = Prim.rts_memory_size();
      heapSizeBytes = Prim.rts_heap_size();
      lastCycleCheckAt;
      cumulativeTopUpsSucceeded;
      cumulativeTopUpsFailed;
      balanceEventsTotal;
      logEntriesCount = logEntries.size();
    });
  };

  // The caller's own balance-event stream (newest-first, capped). Anonymous
  // callers get an empty list — same soft-deny shape as getTrackedCanisters.
  public shared query ({ caller }) func getMyBalanceHistory() : async [BalanceEvent] {
    switch (balanceEvents.get(caller)) {
      case (?arr) arr;
      case null { [] };
    };
  };

  // Filtered, newest-first page of the operational/audit log. `beforeSeq` is a
  // strictly-below cursor (pass the last received entry's seq for the next
  // page); a full page (`size == limit`) means there may be more.
  public shared query ({ caller }) func adminGetLogs(filter : LogFilter) : async Result.Result<[LogEntry], AdminError> {
    if (caller.isAnonymous()) return #err(#anonymous);
    if (not isAdmin(caller)) return #err(#notAdmin);
    let limit = Nat.min(filter.limit, 200);
    let out = List.empty<LogEntry>();
    label scan for (entry in logEntries.vals()) {
      if (out.size() >= limit) break scan;
      switch (filter.beforeSeq) {
        case (?cursor) { if (entry.seq >= cursor) continue scan };
        case null {};
      };
      switch (filter.level) {
        case (?lvl) { if (entry.level != lvl) continue scan };
        case null {};
      };
      switch (filter.category) {
        case (?cat) { if (entry.category != cat) continue scan };
        case null {};
      };
      out.add(entry);
    };
    #ok(out.toArray());
  };

  // The whole capped snapshot history (newest-first, ≤ MAX_METRICS_SNAPSHOTS
  // small records) — the trends dashboard diffs consecutive entries client-side.
  public shared query ({ caller }) func adminGetMetricsSnapshots() : async Result.Result<[MetricsSnapshot], AdminError> {
    if (caller.isAnonymous()) return #err(#anonymous);
    if (not isAdmin(caller)) return #err(#notAdmin);
    #ok(metricsSnapshots);
  };

  // LP / fee-pool observability (US16). Update method (not query) because it
  // awaits the live fee-pool ledger read. Same admin gating as the other
  // admin-* surfaces.
  public shared ({ caller }) func adminGetLpInfo() : async Result.Result<AdminLpInfo, AdminError> {
    if (caller.isAnonymous()) return #err(#anonymous);
    if (not isAdmin(caller)) return #err(#notAdmin);
    let balance = await feePoolBalance();
    #ok({
      feePoolBalanceTcycles = balance;
      pendingHarvestIcp;
      cumulativeFeesTcycles;
      cumulativeAdminFundedTcycles;
      lpPositionId;
      lpHistory;
    });
  };

  // Service-funding observability (US17). Update method (not query) because it
  // awaits the live primary-admin subaccount read via `resolveFeeRouting`.
  // Same admin gating as the other admin-* surfaces.
  public shared ({ caller }) func adminGetServiceFundingInfo() : async Result.Result<AdminServiceFundingInfo, AdminError> {
    if (caller.isAnonymous()) return #err(#anonymous);
    if (not isAdmin(caller)) return #err(#notAdmin);
    let routing = await resolveFeeRouting();
    #ok({
      primaryAdmin;
      serviceFundingThresholdTcycles = settings.serviceFundingThresholdTcycles;
      primaryAdminSubaccountTcycles = routing.subaccountBalance;
      feeRoutingToService = routing.toService;
      cumulativeFeesTcycles;
      cumulativeServiceFundingTcycles;
    });
  };

  // Loyalty observability (US18). A `query` — all reads are in-memory counters.
  // Same admin gating as the other admin-* surfaces.
  public shared query ({ caller }) func adminGetLoyaltyInfo() : async Result.Result<AdminLoyaltyInfo, AdminError> {
    if (caller.isAnonymous()) return #err(#anonymous);
    if (not isAdmin(caller)) return #err(#notAdmin);
    let contribList = List.empty<(Principal, Nat)>();
    for ((p, a) in loyalty.entries()) { contribList.add((p, a.shares)) };
    func bySharesDesc(x : (Principal, Nat), y : (Principal, Nat)) : Order.Order {
      Nat.compare(y.1, x.1);
    };
    let sorted = contribList.toArray().sort(bySharesDesc);
    let topContributors = if (sorted.size() > tunable(MAX_TOP_CONTRIBUTORS)) {
      sorted.sliceToArray(0, tunable(MAX_TOP_CONTRIBUTORS));
    } else { sorted };
    #ok({
      accRewardPerShare;
      totalSharesTcycles = cumulativeFeesTcycles;
      cumulativeSurplusRewardsTcycles;
      cumulativeRebatesGrantedTcycles;
      outstandingRebateCreditTcycles = cumulativeSurplusRewardsTcycles - cumulativeRebatesGrantedTcycles : Nat;
      contributorCount = loyalty.size();
      topContributors;
      harvestHistory;
    });
  };

  // Admin correction for the tracked harvested-ICP counter (2026-07-15 harvest
  // rework). Sets `pendingHarvestIcp` outright. Used once after the 2026-07
  // incident deploy to fold the stranded claimed ICP (5_597_725 e8s) into the
  // next drain, and kept for the counter's deliberate conservative drift
  // (failed drain legs shave fees) — ongoing reconciliation no one-shot
  // migration could provide. The value set must never exceed the
  // backend-owned ICP in the default account.
  public shared ({ caller }) func adminSetPendingHarvestIcp(amount : Nat) : async Result.Result<(), AdminError> {
    if (caller.isAnonymous()) return #err(#anonymous);
    if (not isAdmin(caller)) return #err(#notAdmin);
    log(#info, #admin, "adminSetPendingHarvestIcp " # amount.toText() # " (was " # pendingHarvestIcp.toText() # ")", ?caller);
    pendingHarvestIcp := amount;
    #ok();
  };

  // Admin refund of ICP stranded in the backend's default account (2026-12
  // ICPSwap pause: deposit legs aborted before the unstage fix left staged ICP
  // there). Pays only into `owner`'s own deposit subaccount — never an
  // arbitrary account — and only from the headroom above pendingHarvestIcp.
  // `createdAtTime` (ns, within the ledger's 24h dedup window) makes it
  // idempotent: a retry with the SAME value returns the original block instead
  // of sending twice. No balance event is booked; the aborted leg never booked
  // a debit either.
  //
  // Sent refunds are remembered by owner/amount/createdAtTime, so a re-run
  // returns the landed block BEFORE the headroom check (which that refund
  // shrank) could refuse it. Transient: after an upgrade the ledger's own
  // dedup still blocks a double send, provided headroom allows the attempt.
  transient let refundsSent = Map.empty<Text, Nat>();
  public shared ({ caller }) func adminRefundIcp(owner : Principal, amount : Nat, createdAtTime : Nat64) : async Result.Result<Nat, Text> {
    if (caller.isAnonymous()) return #err("anonymous caller");
    if (not isAdmin(caller)) return #err("not an admin");
    if (amount == 0) return #err("zero amount");
    let key = owner.toText() # "/" # amount.toText() # "/" # createdAtTime.toText();
    switch (refundsSent.get(key)) { case (?block) return #ok(block); case null {} };
    // Default-account ICP moves under these guards (staging, drains, harvest
    // claims); hold them so the headroom check can't race a saga.
    if (lpDrainInFlight or groupSwapInFlight or harvestInFlight) return #err("LP operation in flight; retry");
    lpDrainInFlight := true;
    harvestInFlight := true;

    let icpLedger : ICRC1.Self = actor (Tokens.ledgerCanisterId(#ICP).toText());
    // `finally` releases the guards on every exit, a trap included.
    let sent = try {
      let balance = try {
        await icpLedger.icrc1_balance_of({ owner = Principal.fromActor(self); subaccount = null });
      } catch (e) { return #err("icp ledger unreachable (balance): " # e.message()) };
      let fee = icpLedgerFee();
      if (balance < amount + fee + pendingHarvestIcp) {
        return #err(
          "refund would dip into harvest ICP: balance " # balance.toText() # " < amount + fee " # fee.toText()
          # " + pendingHarvestIcp " # pendingHarvestIcp.toText() # " (a retry of a refund that already landed can also hit this; check the ledger)"
        );
      };
      try {
        await icpLedger.icrc1_transfer({
          from_subaccount = null;
          to = { owner = Principal.fromActor(self); subaccount = ?Subaccount.ofPrincipal(owner) };
          amount;
          fee = ?fee;
          memo = null;
          created_at_time = ?createdAtTime;
        });
      } catch (e) {
        return #err("icp ledger unreachable (transfer): " # e.message() # "; retry with the same createdAtTime");
      };
    } finally {
      lpDrainInFlight := false;
      harvestInFlight := false;
    };
    switch (sent) {
      case (#Ok block) {
        refundsSent.add(key, block);
        log(#info, #admin, "adminRefundIcp " # owner.toText() # " " # amount.toText() # " e8s -> block " # block.toText(), ?caller);
        #ok(block);
      };
      case (#Err(#Duplicate { duplicate_of })) {
        refundsSent.add(key, duplicate_of);
        log(#info, #admin, "adminRefundIcp " # owner.toText() # " " # amount.toText() # " e8s -> block " # duplicate_of.toText() # " (already sent; ledger dedup)", ?caller);
        #ok(duplicate_of);
      };
      case (#Err err) { #err("refund failed: " # debug_show err) };
    };
  };

  // Admin-invoked harvest trigger (US18). Runs the harvest saga and returns the
  // event it just recorded (or a synthesised no-op event if the saga was a
  // guarded no-op). Same admin gating as the other admin-* surfaces.
  public shared ({ caller }) func adminHarvestLpRewards() : async Result.Result<HarvestEvent, AdminError> {
    if (caller.isAnonymous()) return #err(#anonymous);
    if (not isAdmin(caller)) return #err(#notAdmin);
    log(#info, #admin, "adminHarvestLpRewards", ?caller);
    // Apply the same harvest threshold as the recurring path. Below threshold,
    // return a benign zero event (nothing claimed) instead of running the saga; a
    // valuation error falls through so runHarvest surfaces the real failure.
    switch (lpPositionId) {
      case (?pid) {
        if (settings.harvestThresholdTcycles > 0) {
          switch (await harvestPendingMeetsThreshold(pid)) {
            case (#below) {
              return #ok({ at = Int.abs(Time.now()); claimedIcp = 0; claimedTcycles = 0; toAdmin = 0; toSurplus = 0; outcome = #ok });
            };
            case (#meets) {};
            case (#err _)  {};
          };
        };
      };
      case null {};
    };
    await runHarvest();
    let event = switch (harvestHistory.size()) {
      case 0 { { at = Int.abs(Time.now()); claimedIcp = 0; claimedTcycles = 0; toAdmin = 0; toSurplus = 0; outcome = #ok } };
      case _ { harvestHistory[0] };
    };
    #ok(event);
  };

  // Admin-funded LP top-up. Pulls `amount` TCYCLES from the admin's own wallet
  // (icrc2 approve on the client + transfer_from here, like `deposit`) into the
  // fee pool, then runs the same three drain steps (depositFrom → swap half →
  // pair) to fold exactly that amount into the Unicycle-owned position. Mints the
  // position if none exists yet, else increases it. Deliberately never touches
  // `cumulativeFeesTcycles` / `accRewardPerShare` / `loyalty`, so reward share is
  // unaffected: the admin grows position liquidity but earns no loyalty shares.
  // Gating failures return `#err`; everything past the gate folds into the
  // returned LpEvent's `outcome` (same shape as `adminHarvestLpRewards`). Shares
  // the `lpDrainInFlight` guard with `runLpDrain` for mutual exclusion.
  public shared ({ caller }) func adminFundLpPosition(amount : Nat) : async Result.Result<LpEvent, AdminError> {
    if (caller.isAnonymous()) return #err(#anonymous);
    if (not isAdmin(caller)) return #err(#notAdmin);
    log(#info, #lp, "adminFundLpPosition " # amount.toText(), ?caller);
    let now = Int.abs(Time.now());
    func fundErr(msg : Text, tcyclesIn : Nat, icpOut : Nat) : LpEvent {
      { at = now; tcyclesIn; icpOut; positionId = lpPositionId; outcome = #err msg };
    };
    func recordFund(event : LpEvent) {
      lpHistory := History.prependCapped(lpHistory, event, tunable(MAX_LP_EVENTS));
      switch (event.outcome) {
        case (#ok) { log(#info, #lp, "admin lp fund: " # event.tcyclesIn.toText() # " tcycles in, " # event.icpOut.toText() # " icp out", ?caller) };
        case (#err msg) { log(#error, #lp, "admin lp fund failed: " # msg, ?caller) };
      };
    };

    if (amount == 0) return #ok(fundErr("zero amount", 0, 0));

    // Claim the saga guard synchronously, before the first await — mutual
    // exclusion with the timer-driven drain (and concurrent admin funds),
    // plus the group swap (shared ICP-ledger allowance slot; 2026-07-15
    // design, D4). Released on every return path below.
    if (lpDrainInFlight or groupSwapInFlight) return #ok(fundErr("LP operation in flight; retry", 0, 0));
    lpDrainInFlight := true;

    // Before pulling the admin's funds: a paused pool would only park them in
    // the fee pool.
    switch (await swapPoolUsable()) {
      case (#err msg) { lpDrainInFlight := false; return #ok(fundErr(msg, 0, 0)) };
      case (#ok) {};
    };

    // Step 0: pull the admin's TCYCLES from their wallet into the fee pool
    // (backend default account). The transfer_from fee is paid by the admin's
    // account, so the pool is credited exactly `amount`.
    let ledger : ICRC2.Self = actor (Tokens.ledgerCanisterId(#TCYCLES).toText());
    let pulled = try {
      await ledger.icrc2_transfer_from({
        spender_subaccount = null;
        from = { owner = caller; subaccount = null };
        to = { owner = Principal.fromActor(self); subaccount = null };
        amount;
        fee = null;
        memo = null;
        created_at_time = null;
      });
    } catch (e) {
      lpDrainInFlight := false;
      return #ok(fundErr("transfer_from unreachable: " # e.message(), 0, 0));
    };
    switch (pulled) {
      case (#Err err) { lpDrainInFlight := false; return #ok(fundErr("transfer_from: " # debug_show err, 0, 0)) };
      case (#Ok _)    {};
    };
    // Funds are now committed to the LP flow — count them even if a later step
    // parks them in the fee pool (the next drain folds them into the position).
    cumulativeAdminFundedTcycles += amount;

    // Steps 1-3: shared drain saga, scoped to exactly `amount` and no harvest
    // ICP — pre-existing fee-pool funds and pendingHarvestIcp are untouched
    // (the helpers approve/depositFrom a specific amount).
    let event = await drainIntoLp(amount, 0, now);
    recordFund(event);
    lpDrainInFlight := false;
    #ok(event);
  };

  // Admin-triggerable test of the US22 hotkey submission path. US22 has no
  // automatic trigger yet (those are US24+), so the submission helper is
  // verified — and operationally confirmable ("is this SNS's hotkey live?") —
  // by an admin calling it directly. Returns the new `proposal_id` on success,
  // or the governance/config error. Not an SNS twin (an SNS would need a
  // registered function to call it, which is US23).
  public shared ({ caller }) func adminSubmitSnsTestMotion(governance : Principal, summary : Text) : async Result.Result<Nat, Text> {
    if (not isAdmin(caller)) return #err("not admin");
    log(#info, #admin, "adminSubmitSnsTestMotion " # governance.toText(), ?caller);
    await submitSnsMotionProposal(governance, "Unicycle hotkey test", summary);
  };

  // Admin-gated runner for the US23 one-time setup. Runs the same `runSnsSetup`
  // core the `snsSetup` twin uses, but returns the per-function registration
  // outcomes so an operator can see exactly which functions registered (the twin
  // returns `()` / traps, so it is unobservable locally).
  public shared ({ caller }) func adminSnsSetup(
    governance : Principal,
    neuronId : Blob,
    baseFunctionId : Nat64,
  ) : async Result.Result<[SnsFunctionRegistration], Text> {
    if (not isAdmin(caller)) return #err("not admin");
    let root = switch (await resolveSnsRoot(governance)) {
      case (?r) r;
      case null { return #err("governance is not a recognized SNS") };
    };
    if (neuronId.size() != 32) return #err("neuronId must be 32 bytes");
    log(#info, #admin, "adminSnsSetup " # governance.toText(), ?caller);
    #ok(await runSnsSetup(governance, root, neuronId, baseFunctionId));
  };

  // Admin-gated runner for deregister. Runs the same runSnsDeregister core the
  // snsDeregister twin uses, but returns the structured report so an operator can
  // see exactly what was withdrawn / removed (the twin returns ()).
  public shared ({ caller }) func adminSnsDeregister(governance : Principal) : async Result.Result<Types.SnsDeregisterReport, Text> {
    if (not isAdmin(caller)) return #err("not admin");
    let root = switch (await resolveSnsRoot(governance)) {
      case (?r) r;
      case null { return #err("governance is not a recognized SNS") };
    };
    log(#info, #admin, "adminSnsDeregister " # governance.toText(), ?caller);
    #ok(await runSnsDeregister(governance, root));
  };

  // Admin-gated observability for the US24 automatic deposit check. The real path
  // is timer-driven and returns nothing, so — mirroring `adminSubmitSnsTestMotion`
  // / `adminSnsSetup` — an admin runs the same `checkSnsDeposit` core for one SNS
  // and gets back the structured outcome (it faithfully honours the cooldown).
  public shared ({ caller }) func adminSnsRunDepositCheck(governance : Principal) : async Result.Result<SnsDepositCheckOutcome, Text> {
    if (not isAdmin(caller)) return #err("not admin");
    let root = switch (await resolveSnsRoot(governance)) {
      case (?r) r;
      case null { return #err("governance is not a recognized SNS") };
    };
    let cfg = switch (snsDepositConfig.get(root)) {
      case (?c) c;
      case null { return #err("no deposit config set for this SNS") };
    };
    #ok(await checkSnsDeposit(governance, root, cfg));
  };

  // Admin-gated observability for the US25 automatic report check (mirrors
  // `adminSnsRunDepositCheck`): runs the same `checkSnsReport` core for one SNS
  // and returns the structured outcome (faithfully honouring the cadence guard).
  public shared ({ caller }) func adminSnsRunReportCheck(governance : Principal) : async Result.Result<SnsReportCheckOutcome, Text> {
    if (not isAdmin(caller)) return #err("not admin");
    let root = switch (await resolveSnsRoot(governance)) {
      case (?r) r;
      case null { return #err("governance is not a recognized SNS") };
    };
    let cfg = switch (snsReportConfig.get(root)) {
      case (?c) c;
      case null { return #err("no report config set for this SNS") };
    };
    #ok(await checkSnsReport(governance, root, cfg));
  };

  // Admin-gated observability for the US26 automatic drain-alert check (mirrors
  // `adminSnsRunReportCheck`): runs the same `checkSnsDrainAlert` core for one SNS
  // and returns the structured outcome (faithfully honouring the cooldown guard).
  public shared ({ caller }) func adminSnsRunDrainAlertCheck(governance : Principal) : async Result.Result<SnsDrainAlertCheckOutcome, Text> {
    if (not isAdmin(caller)) return #err("not admin");
    let root = switch (await resolveSnsRoot(governance)) {
      case (?r) r;
      case null { return #err("governance is not a recognized SNS") };
    };
    let cfg = switch (snsDrainAlertConfig.get(root)) {
      case (?c) c;
      case null { return #err("no drain-alert config set for this SNS") };
    };
    #ok(await checkSnsDrainAlert(governance, root, cfg));
  };

  // ---------------------------------------------------------------------------
  // Ingress message inspection (todo-25) — cycle-drain pre-filter.
  //
  // `inspect` runs on a single replica *before* consensus and lets us reject an
  // obviously-illegitimate ingress update call before it costs the canister the
  // cycles of consensus + argument decoding + any inter-canister fan-out. It is
  // NOT a security boundary (it runs on one, possibly-malicious replica and is
  // never invoked for inter-canister or query calls) so every check below is
  // *also* enforced inside the method itself (`isAdmin` / `requireSnsRoot` /
  // `isAnonymous`). This is purely an optimization that makes spam cheap to shed.
  //
  // Buckets (the rest fall through to `accept`):
  //   * admin-only update methods        → require `isAdmin(caller)`. These fan
  //     out to ledger / swap-pool / mgmt calls, so unauthenticated spam is the
  //     most expensive to let through.
  //   * SNS governance-only execute twins → reject ALL ingress. Their only
  //     legitimate caller is an SNS governance canister (an inter-canister call,
  //     which bypasses inspect entirely), so any message that reaches inspect is
  //     an attacker — and letting one through would trigger `resolveSnsRoot`'s
  //     live SNS-Wasm registry refresh (an inter-canister call) per spam call.
  //   * authenticated user methods        → reject the anonymous principal.
  //
  // Payloads are typed `Any` (we never decode them here, only the caller + the
  // raw `arg` size matter). The global cap sheds oversized argument blobs up
  // front: every real call is well under 1 KiB — the only variable-size arg is
  // a `CanisterConfig` nickname (a short UI label). 4 KiB
  // leaves comfortable headroom while bounding how much junk an identity-passing
  // caller can force the canister to ingest per message: inspect doesn't decode
  // the arg, so a malformed-but-accepted blob is paid for at induction, then
  // traps on decode inside the method (before the todo-24 rate limiter sees it).
  transient let MAX_INGRESS_ARG_BYTES : Nat = 4_096; // 4 KiB

  // The batch tracking methods carry up to BatchTrack.MAX_ENTRIES entries, so
  // the 4 KiB cap above would reject legitimate calls. 100 entries at a
  // worst-case ~120 bytes is ~12 KiB; 32 KiB leaves headroom while still
  // bounding what an identity-passing caller can force the canister to ingest.
  transient let MAX_BATCH_INGRESS_ARG_BYTES : Nat = 32_768; // 32 KiB

  system func inspect(
    {
      caller : Principal;
      arg : Blob;
      // moc requires inspect's `msg` variant to enumerate *every* public method.
      // Payloads are `Any` — we branch on `caller` + the raw `arg` size only,
      // never on decoded arguments. The actual accept/reject decisions live in
      // the `switch` below; anything not in an explicit bucket there is accepted
      // (queries never reach inspect; the `get*` / `*Validate` reads are public).
      msg : {
        #addAdmin : Any;
        #addTrackedSns : Any;
        #adminFundLpPosition : Any;
        #adminGetLogs : Any;
        #adminGetLoyaltyInfo : Any;
        #adminGetLpInfo : Any;
        #adminGetMetrics : Any;
        #adminGetMetricsSnapshots : Any;
        #adminGetServiceFundingInfo : Any;
        #adminGetTimerInfo : Any;
        #adminHarvestLpRewards : Any;
        #adminListTracked : Any;
        #adminListTopUps : Any;
        #adminRemoveCanister : Any;
        #adminListTunables : Any;
        #adminSetPendingHarvestIcp : Any;
        #adminRefundIcp : Any;
        #adminListAutoSuspended : Any;
        #adminRestoreAutoSuspended : Any;
        #adminSetTunable : Any;
        #adminSnsDeregister : Any;
        #adminSnsRunDepositCheck : Any;
        #adminSnsRunDrainAlertCheck : Any;
        #adminSnsRunReportCheck : Any;
        #adminSnsSetup : Any;
        #adminSubmitSnsTestMotion : Any;
        #amIAdmin : Any;
        #asSnsBatchTrackCanisters : Any;
        #asSnsGetCanisterHistory : Any;
        #asSnsGetFleetSummary : Any;
        #asSnsGetTrackedCanisters : Any;
        #asSnsProposeSetDepositConfig : Any;
        #asSnsProposeSetDrainAlertConfig : Any;
        #asSnsProposeSetReportConfig : Any;
        #asSnsProposeUpsertCanister : Any;
        #asSnsRecordCyclesNow : Any;
        #asSnsRemoveCanister : Any;
        #asSnsSetCanisterSuspended : Any;
        #asSnsUpsertCanister : Any;
        #batchTrackCanisters : Any;
        #deposit : Any;
        #getAdmins : Any;
        #getAdminSettings : Any;
        #getBlackholeCanister : Any;
        #getCachedControllers : Any;
        #getCanisterHistory : Any;
        #getCmcCanister : Any;
        #getDepositAccount : Any;
        #getFeePoolAccount : Any;
        #getFleetSummary : Any;
        #getIcpSwapPool : Any;
        #getMyBalanceHistory : Any;
        #getMyLoyaltyStatus : Any;
        #getMySnsAdminRoots : Any;
        #getMyTrackedSnsRoots : Any;
        #getOnboardedSnsRoots : Any;
        #getPrimaryAdmin : Any;
        #getSnsAdmins : Any;
        #getSnsDepositAccount : Any;
        #getSnsDepositConfig : Any;
        #getSnsDrainAlertConfig : Any;
        #getSnsProposalNeuron : Any;
        #getSnsProposalNeuronByRoot : Any;
        #getSnsReportConfig : Any;
        #getSnsWasmCanister : Any;
        #getSnsWithdrawDestination : Any;
        #getTimerSchedule : Any;
        #getTrackedCanisters : Any;
        #recordCyclesNow : () -> Principal; // arg decoded for the rate pre-check below
        #removeAdmin : Any;
        #removeCanister : Any;
        #removeTrackedSns : Any;
        #setBlackholeCanister : Any;
        #setCanisterSuspended : Any;
        #setIcpSwapPool : Any;
        #setPrimaryAdmin : Any;
        #snsDeregister : Any;
        #snsDeregisterValidate : Any;
        #snsGrantAdmin : Any;
        #snsGrantAdminValidate : Any;
        #snsRecordCyclesNow : Any;
        #snsRecordCyclesNowValidate : Any;
        #snsRemoveCanister : Any;
        #snsRemoveCanisterValidate : Any;
        #snsRevokeAdmin : Any;
        #snsRevokeAdminValidate : Any;
        #snsSetCanisterSuspended : Any;
        #snsSetCanisterSuspendedValidate : Any;
        #snsSetDepositConfig : Any;
        #snsSetDepositConfigValidate : Any;
        #snsSetDrainAlertConfig : Any;
        #snsSetDrainAlertConfigValidate : Any;
        #snsSetProposalNeuron : Any;
        #snsSetProposalNeuronValidate : Any;
        #snsSetReportConfig : Any;
        #snsSetReportConfigValidate : Any;
        #snsSetWithdrawDestination : Any;
        #snsSetWithdrawDestinationValidate : Any;
        #snsSetup : Any;
        #snsSetupValidate : Any;
        #snsUpsertCanister : Any;
        #snsUpsertCanisterValidate : Any;
        #snsWithdraw : Any;
        #snsWithdrawValidate : Any;
        #updateAdminSettings : Any;
        #upsertCanister : Any;
        #whoami : Any;
        #withdraw : Any;
      };
    }
  ) : Bool {
    // Per-method arg cap: the batch methods legitimately carry many entries,
    // everything else stays on the tight global bound.
    let maxArg = switch (msg) {
      case (#batchTrackCanisters _ or #asSnsBatchTrackCanisters _) { MAX_BATCH_INGRESS_ARG_BYTES };
      case (_) { MAX_INGRESS_ARG_BYTES };
    };
    if (arg.size() > maxArg) return false;

    switch (msg) {
      // Admin-only: mirror the internal `isAdmin(caller)` gate.
      case (
        #addAdmin _ or #removeAdmin _ or #setPrimaryAdmin _ or #setIcpSwapPool _
        or #setBlackholeCanister _
        or #updateAdminSettings _ or #adminGetLpInfo _ or #adminGetServiceFundingInfo _
        or #adminFundLpPosition _
        or #adminHarvestLpRewards _ or #adminSubmitSnsTestMotion _ or #adminSnsSetup _
        or #adminSnsRunDepositCheck _ or #adminSnsRunReportCheck _
        or #adminSnsRunDrainAlertCheck _
        or #adminRemoveCanister _ or #adminRestoreAutoSuspended _ or #adminSnsDeregister _
        or #adminSetPendingHarvestIcp _ or #adminRefundIcp _ or #adminSetTunable _
      ) { isAdmin(caller) };

      // SNS governance-only execute twins: legitimate callers are governance
      // canisters (inter-canister → never reaches inspect), so reject all ingress.
      case (
        #snsWithdraw _ or #snsUpsertCanister _
        or #snsSetCanisterSuspended _ or #snsRemoveCanister _ or #snsRecordCyclesNow _
        or #snsSetProposalNeuron _ or #snsGrantAdmin _ or #snsRevokeAdmin _
        or #snsSetDepositConfig _ or #snsSetReportConfig _ or #snsSetDrainAlertConfig _
        or #snsSetup _ or #snsSetWithdrawDestination _ or #snsDeregister _
      ) { false };

      // Manual "check now": reject anonymous, then shed a caller that has
      // already hit its todo-24 manual-check cap — a best-effort, read-only
      // mirror of `registerManualCheck` (inspect can read `manualChecks` but not
      // mutate it, so `recordCyclesNowFor` stays the authoritative enforcer; a
      // burst can still slip a few past before the committed state reflects them,
      // and the method rejects those). Decoding the canisterId arg also rejects a
      // malformed payload here rather than trapping inside the method.
      case (#recordCyclesNow getCanisterId) {
        if (caller.isAnonymous()) { false } else {
          let prior = switch (manualChecks.get(caller)) { case null { [] }; case (?cs) { cs } };
          switch (RateLimit.register(prior, getCanisterId(), Int.abs(Time.now()))) {
            case (#denied) { false };
            case (#ok _) { true };
          };
        };
      };

      // Authenticated user methods: reject the anonymous principal.
      case (
        #deposit _ or #withdraw _ or #upsertCanister _ or #setCanisterSuspended _
        or #removeCanister _ or #addTrackedSns _ or #removeTrackedSns _ or #asSnsUpsertCanister _
        or #asSnsSetCanisterSuspended _ or #asSnsRemoveCanister _ or #asSnsRecordCyclesNow _
        or #asSnsProposeSetDepositConfig _ or #asSnsProposeSetReportConfig _
        or #asSnsProposeSetDrainAlertConfig _ or #asSnsProposeUpsertCanister _
        or #batchTrackCanisters _ or #asSnsBatchTrackCanisters _
      ) { not caller.isAnonymous() };

      // Queries never reach inspect; public SNS reads / `*Validate` twins accept.
      case (_) { true };
    };
  };

  // Re-armed on every install/upgrade — mo:core/Timer timers are not
  // persisted across upgrades, and re-running the actor body is the
  // documented re-establishment pattern. `var` so updateAdminSettings can
  // cancel-and-rearm with a fresh interval.
  transient var cycleCheckTimerId : Nat = Timer.recurringTimer<system>(
    #seconds(settings.cycleCheckIntervalSeconds),
    performCycleCheck,
  );

  // Bootstrap cachedControllers right after install/upgrade. Actor bodies are
  // synchronous so we can't await mgmt.canister_info directly — a 0-delay
  // timer is the standard pattern for "async setup at canister start".
  ignore Timer.setTimer<system>(#nanoseconds(0), refreshControllers);

  // Bootstrap the SNS governance→root cache from the NNS SNS-Wasm registry on
  // every install/upgrade — same 0-delay pattern (US21).
  ignore Timer.setTimer<system>(#nanoseconds(0), refreshSnsRegistry);
};

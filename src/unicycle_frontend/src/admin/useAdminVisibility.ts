import { useCallback, useEffect, useState } from 'react';
import type { Identity } from '@icp-sdk/core/agent';
import type { Principal } from '@icp-sdk/core/principal';
import { createUnicycleBackendActor } from '../auth/actor';
import { AdminRemoveCanisterError } from '../bindings/unicycle_backend/unicycle_backend';
import type {
  AdminMetrics,
  AdminTimerInfo,
} from '../bindings/unicycle_backend/unicycle_backend';

export type RemoveTrackedResult = { ok: true } | { ok: false; message: string; detail?: string };

// Service-wide metrics + timer state. The two big tables are paged separately
// (see useAdminTables) so they can be filtered and navigated independently of
// this strip's refresh.
export interface AdminVisibilityState {
  timerInfo: AdminTimerInfo | null;
  metrics: AdminMetrics | null;
  loading: boolean;
  error: string | null;
  refresh: () => void;
  removeTracked: (owner: Principal, canisterId: Principal) => Promise<RemoveTrackedResult>;
}

export function useAdminVisibility(identity: Identity | null): AdminVisibilityState {
  const [timerInfo, setTimerInfo] = useState<AdminTimerInfo | null>(null);
  const [metrics, setMetrics] = useState<AdminMetrics | null>(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [tick, setTick] = useState(0);

  const refresh = useCallback(() => setTick((n) => n + 1), []);

  const removeTracked = useCallback(
    async (owner: Principal, canisterId: Principal): Promise<RemoveTrackedResult> => {
      if (!identity) return { ok: false, message: 'Not signed in' };
      try {
        const res = await createUnicycleBackendActor(identity).adminRemoveCanister(owner, canisterId);
        if (res.__kind__ === 'ok') return { ok: true };
        const err = res.err;
        const message =
          err === AdminRemoveCanisterError.topUpInFlight
            ? 'A top-up is in flight for this canister — try again shortly.'
            : err === AdminRemoveCanisterError.notTracked
              ? 'Already removed.'
              : err === AdminRemoveCanisterError.notAdmin
                ? 'Not authorized.'
                : 'Could not remove canister.';
        return { ok: false, message, detail: String(err) };
      } catch (e) {
        return { ok: false, message: e instanceof Error ? e.message : String(e) };
      }
    },
    [identity],
  );

  useEffect(() => {
    if (!identity) {
      setTimerInfo(null);
      setMetrics(null);
      setError(null);
      setLoading(false);
      return;
    }

    let cancelled = false;
    setLoading(true);

    const backend = createUnicycleBackendActor(identity);
    Promise.all([backend.adminGetTimerInfo(), backend.adminGetMetrics()])
      .then(([ti, m]) => {
        if (cancelled) return;
        setTimerInfo(ti.__kind__ === 'ok' ? ti.ok : null);
        setMetrics(m.__kind__ === 'ok' ? m.ok : null);
        const firstErr = (ti.__kind__ === 'err' && ti.err) || (m.__kind__ === 'err' && m.err) || null;
        setError(firstErr ? JSON.stringify(firstErr) : null);
        setLoading(false);
      })
      .catch((e: unknown) => {
        if (cancelled) return;
        setError(e instanceof Error ? e.message : String(e));
        setLoading(false);
      });

    return () => {
      cancelled = true;
    };
  }, [identity, tick]);

  return { timerInfo, metrics, loading, error, refresh, removeTracked };
}

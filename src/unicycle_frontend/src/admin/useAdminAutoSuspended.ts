import { useCallback, useEffect, useState } from 'react';
import type { Identity } from '@icp-sdk/core/agent';
import type { Principal } from '@icp-sdk/core/principal';
import { createUnicycleBackendActor } from '../auth/actor';
import { AdminRestoreError } from '../bindings/unicycle_backend/unicycle_backend';
import type { AdminSuspendedRow } from '../bindings/unicycle_backend/unicycle_backend';
import type { RemoveTrackedResult } from './useAdminVisibility';

// Auto-suspended canisters across the fleet (unpaged — the backend auto-removes
// suspended entries after 60 days, so the set stays small) plus the admin
// restore action.
export interface AdminAutoSuspendedState {
  rows: AdminSuspendedRow[] | null;
  loading: boolean;
  error: string | null;
  refresh: () => void;
  restore: (owner: Principal, canisterId: Principal) => Promise<RemoveTrackedResult>;
}

export function useAdminAutoSuspended(identity: Identity | null): AdminAutoSuspendedState {
  const [rows, setRows] = useState<AdminSuspendedRow[] | null>(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [tick, setTick] = useState(0);

  const refresh = useCallback(() => setTick((n) => n + 1), []);

  const restore = useCallback(
    async (owner: Principal, canisterId: Principal): Promise<RemoveTrackedResult> => {
      if (!identity) return { ok: false, message: 'Not signed in' };
      try {
        const res = await createUnicycleBackendActor(identity).adminRestoreAutoSuspended(owner, canisterId);
        if (res.__kind__ === 'ok') return { ok: true };
        const err = res.err;
        const message =
          err === AdminRestoreError.notAutoSuspended
            ? 'No longer auto-suspended (already restored, or the owner changed it).'
            : err === AdminRestoreError.notTracked
              ? 'No longer tracked.'
              : err === AdminRestoreError.notAdmin
                ? 'Not authorized.'
                : 'Could not restore canister.';
        return { ok: false, message, detail: String(err) };
      } catch (e) {
        return { ok: false, message: e instanceof Error ? e.message : String(e) };
      }
    },
    [identity],
  );

  useEffect(() => {
    if (!identity) {
      setRows(null);
      setError(null);
      setLoading(false);
      return;
    }

    let cancelled = false;
    setLoading(true);

    createUnicycleBackendActor(identity)
      .adminListAutoSuspended()
      .then((res) => {
        if (cancelled) return;
        if (res.__kind__ === 'ok') {
          setRows(res.ok);
          setError(null);
        } else {
          setError(JSON.stringify(res.err));
        }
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

  return { rows, loading, error, refresh, restore };
}

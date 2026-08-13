import { useCallback, useEffect, useState } from 'react';
import type { Identity } from '@icp-sdk/core/agent';
import type { Principal } from '@icp-sdk/core/principal';
import { createUnicycleBackendActor } from '../auth/actor';
import type {
  AdminPageArg,
  AdminTopUpRow,
  AdminTrackedRow,
} from '../bindings/unicycle_backend/unicycle_backend';

export interface AdminTablePage<Row> {
  rows: Row[] | null;
  total: number;
  page: number;
  pageSize: number;
  owner: Principal | null;
  canisterId: Principal | null;
  loading: boolean;
  error: string | null;
  setPage: (page: number) => void;
  setPageSize: (size: number) => void;
  setOwner: (p: Principal | null) => void;
  setCanisterId: (p: Principal | null) => void;
  refresh: () => void;
}

type PageResult<Row> =
  | { __kind__: 'ok'; ok: { rows: Row[]; total: bigint } }
  | { __kind__: 'err'; err: unknown };

// One offset/limit reader shared by both admin tables. The backend clamps
// `limit` and returns the filter-matched `total`, which is what drives the page
// count — so the hook never has to know how big the fleet is.
function useAdminTablePage<Row>(
  identity: Identity | null,
  fetchPage: (identity: Identity, arg: AdminPageArg) => Promise<PageResult<Row>>,
): AdminTablePage<Row> {
  const [rows, setRows] = useState<Row[] | null>(null);
  const [total, setTotal] = useState(0);
  const [page, setPage] = useState(0);
  const [pageSize, setPageSizeState] = useState(20);
  const [owner, setOwnerState] = useState<Principal | null>(null);
  const [canisterId, setCanisterIdState] = useState<Principal | null>(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [tick, setTick] = useState(0);

  const refresh = useCallback(() => setTick((n) => n + 1), []);

  // A narrower filter or a bigger page can leave the current offset past the
  // end, which would show an empty page over a non-empty result. Reset.
  const setPageSize = useCallback((n: number) => {
    setPageSizeState(n);
    setPage(0);
  }, []);
  const setOwner = useCallback((p: Principal | null) => {
    setOwnerState(p);
    setPage(0);
  }, []);
  const setCanisterId = useCallback((p: Principal | null) => {
    setCanisterIdState(p);
    setPage(0);
  }, []);

  useEffect(() => {
    if (!identity) {
      setRows(null);
      setTotal(0);
      setError(null);
      setLoading(false);
      return;
    }

    let cancelled = false;
    setLoading(true);

    fetchPage(identity, {
      offset: BigInt(page * pageSize),
      limit: BigInt(pageSize),
      ...(owner ? { owner } : {}),
      ...(canisterId ? { canisterId } : {}),
    })
      .then((res) => {
        if (cancelled) return;
        if (res.__kind__ === 'ok') {
          setRows(res.ok.rows);
          setTotal(Number(res.ok.total));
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
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [identity, page, pageSize, owner, canisterId, tick]);

  return {
    rows,
    total,
    page,
    pageSize,
    owner,
    canisterId,
    loading,
    error,
    setPage,
    setPageSize,
    setOwner,
    setCanisterId,
    refresh,
  };
}

export function useAdminTracked(identity: Identity | null): AdminTablePage<AdminTrackedRow> {
  return useAdminTablePage(identity, (id, arg) => createUnicycleBackendActor(id).adminListTracked(arg));
}

export function useAdminTopUps(identity: Identity | null): AdminTablePage<AdminTopUpRow> {
  return useAdminTablePage(identity, (id, arg) => createUnicycleBackendActor(id).adminListTopUps(arg));
}

// Admin panel: canisters the backend auto-suspended after repeated failed
// top-ups, with a per-row Restore. For undoing suspensions a service-side
// outage caused (2026-12 ICPSwap pause). Manual suspensions are not listed —
// those were the owner's choice.
import { useMemo, useState } from 'react';
import type { Identity } from '@icp-sdk/core/agent';
import type { Principal } from '@icp-sdk/core/principal';
import { Panel, Empty, ErrorText, CopyId } from '../ui/primitives';
import { Icon } from '../ui/icons';
import { fmtAgo, fmtDateTime, fmtUntil, nsToMs } from '../ui/format';
import { useNow } from '../ui/now';
import { useToast } from '../ui/toast';
import { useAdminAutoSuspended } from '../admin/useAdminAutoSuspended';

export function AdminAutoSuspended({ identity, onRestored }: { identity: Identity; onRestored: () => void }) {
  const now = useNow();
  const toast = useToast();
  const suspended = useAdminAutoSuspended(identity);
  const [newestFirst, setNewestFirst] = useState(true);
  const [restoring, setRestoring] = useState<string | null>(null);

  const rows = useMemo(() => {
    const r = [...(suspended.rows ?? [])];
    r.sort((a, b) => {
      if (a.suspendedAt === b.suspendedAt) return 0;
      return (a.suspendedAt > b.suspendedAt) === newestFirst ? -1 : 1;
    });
    return r;
  }, [suspended.rows, newestFirst]);

  const doRestore = async (owner: Principal, canisterId: Principal) => {
    setRestoring(`${owner.toString()}/${canisterId.toString()}`);
    const res = await suspended.restore(owner, canisterId);
    setRestoring(null);
    toast(
      res.ok ? (
        <>
          <Icon name="check" size={14} style={{ color: 'var(--accent-ink)' }} />
          Restored — top-ups resume on the next sweep
        </>
      ) : (
        <>
          <Icon name="x" size={14} style={{ color: 'var(--crit)' }} />
          <ErrorText error={res} />
        </>
      ),
    );
    // On failure too: the row's state changed under us, so re-read either way.
    suspended.refresh();
    if (res.ok) onRestored();
  };

  return (
    <Panel
      flush
      title="Auto-suspended canisters"
      eyebrow={`// ${suspended.rows?.length ?? 0} after repeated failures`}
      actions={
        <button className="btn sm" onClick={() => suspended.refresh()} disabled={suspended.loading} title="Refresh">
          <Icon name="refresh" size={13} />
        </button>
      }
    >
      {suspended.error ? (
        <div className="faint" style={{ fontSize: 11.5, padding: 'var(--pad)' }}>
          Failed to load auto-suspended canisters: {suspended.error}
        </div>
      ) : rows.length === 0 ? (
        <Empty icon="canisters" title="None auto-suspended">
          No canisters are suspended after repeated failures.
        </Empty>
      ) : (
        <table className="tbl">
          <thead>
            <tr>
              <th
                style={{ cursor: 'pointer', userSelect: 'none', color: 'var(--accent-ink)' }}
                onClick={() => setNewestFirst((v) => !v)}
                title="Sort by suspension date"
              >
                <span style={{ display: 'inline-flex', alignItems: 'center', gap: 4 }}>
                  Suspended
                  <Icon name={newestFirst ? 'arrowDown' : 'arrowUp'} size={11} style={{ color: 'var(--accent-ink)' }} />
                </span>
              </th>
              <th>Owner</th>
              <th>Canister</th>
              <th className="num">Failures</th>
              <th>Last error</th>
              <th>Removed in</th>
              <th></th>
            </tr>
          </thead>
          <tbody>
            {rows.map((row) => {
              const key = `${row.owner.toString()}/${row.canisterId.toString()}`;
              const at = nsToMs(row.suspendedAt);
              return (
                <tr key={key}>
                  <td className="mono" style={{ fontSize: 11 }}>
                    {fmtDateTime(at)}
                    <div className="faint">{fmtAgo(at, now)}</div>
                  </td>
                  <td><CopyId id={row.owner.toString()} head={6} tail={4} size={11} faint /></td>
                  <td>
                    <CopyId id={row.canisterId.toString()} head={8} tail={5} size={11.5} />
                    {row.nickname && <div className="faint" style={{ fontSize: 10.5 }}>{row.nickname}</div>}
                  </td>
                  <td className="num mono">{row.consecutiveFailures.toString()}</td>
                  <td>
                    {row.lastError ? (
                      <div
                        className="mono"
                        style={{ fontSize: 9.5, color: 'var(--crit)', maxWidth: 320, whiteSpace: 'normal', lineHeight: 1.4 }}
                        title={fmtDateTime(nsToMs(row.lastError.at))}
                      >
                        {row.lastError.message}
                      </div>
                    ) : (
                      <span className="faint">—</span>
                    )}
                  </td>
                  <td className="mono faint" style={{ fontSize: 11 }} title={fmtDateTime(nsToMs(row.suspendedUntil))}>
                    {fmtUntil(nsToMs(row.suspendedUntil), now)}
                  </td>
                  <td style={{ textAlign: 'right' }}>
                    <button
                      className="btn sm"
                      disabled={restoring !== null}
                      onClick={() => doRestore(row.owner, row.canisterId)}
                      title="Lift the suspension and reset the failure count"
                    >
                      {restoring === key ? 'Restoring…' : 'Restore'}
                    </button>
                  </td>
                </tr>
              );
            })}
          </tbody>
        </table>
      )}
    </Panel>
  );
}

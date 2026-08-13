// Shared UI primitives. Port of design_files/ui.jsx to typed React.
import { useEffect, useState } from 'react';
import type { CSSProperties, ReactNode } from 'react';
import { Icon, type IconName } from './icons';
import {
  fmtDate,
  fmtPid,
  fmtTC,
  fmtTCFull,
  fmtUntil,
  MAX_RUNWAY_DAYS,
  statusClass,
  statusColor,
  STATUS_LABEL,
  type Status,
  type UserError,
} from './format';

const TC_UNIT = 1e12;
const DAY_MS = 86_400_000;

export function Panel({
  title,
  eyebrow,
  actions,
  children,
  flush,
  className = '',
  style,
  bodyStyle,
}: {
  title?: ReactNode;
  eyebrow?: ReactNode;
  actions?: ReactNode;
  children?: ReactNode;
  flush?: boolean;
  className?: string;
  style?: CSSProperties;
  bodyStyle?: CSSProperties;
}) {
  return (
    <section className={`panel ${className}`} style={style}>
      {(title || actions || eyebrow) && (
        <header className="panel-head">
          <div>
            {eyebrow && <div className="eyebrow" style={{ marginBottom: 2 }}>{eyebrow}</div>}
            {title && <div className="h2">{title}</div>}
          </div>
          <div style={{ marginLeft: 'auto', display: 'flex', gap: 8, alignItems: 'center' }}>{actions}</div>
        </header>
      )}
      <div className={`panel-body ${flush ? 'flush' : ''}`} style={bodyStyle}>
        {children}
      </div>
    </section>
  );
}

export function Stat({
  label,
  value,
  unit,
  sub,
  icon,
  size = 26,
  accent = false,
  status,
}: {
  label: ReactNode;
  value: ReactNode;
  unit?: ReactNode;
  sub?: ReactNode;
  icon?: ReactNode;
  size?: number;
  accent?: boolean;
  status?: Status;
}) {
  return (
    <div className="stat">
      <div className="stat-label eyebrow">
        {icon}
        {label}
      </div>
      <div
        className="stat-value"
        style={{ fontSize: size, color: accent ? 'var(--accent-ink)' : status ? statusColor(status) : 'var(--text)' }}
      >
        {value}
        {unit && <span className="unit">{unit}</span>}
      </div>
      {sub && <div className="faint" style={{ fontSize: 11.5, fontFamily: "'JetBrains Mono', monospace" }}>{sub}</div>}
    </div>
  );
}

// A TCYCLES amount: the rounded `fmtTC` display, with its fully-expanded
// 12-decimal value revealed on hover (native title tooltip). Renders only the
// number — call sites keep their own " TC" suffix and styling.
export function TC({ raw, dp = 2 }: { raw: bigint | number | null | undefined; dp?: number }) {
  if (raw === null || raw === undefined) return <>{fmtTC(raw, dp)}</>;
  return <span title={`${fmtTCFull(raw)} TC`}>{fmtTC(raw, dp)}</span>;
}

// Trailing-window average daily burn, in TC/day. A null rate is "measuring"
// (under a day of history); 0 is a real reading — a genuinely idle canister — so
// it shows as 0.00 rather than an em dash. `unit` appends "TC" for callers that
// don't carry it in a column header.
export function BurnPerDay({ cycles, unit }: { cycles: number | null; unit?: boolean }) {
  if (cycles === null) {
    return <span className="faint" title="measuring — needs ≥1 day of history">—</span>;
  }
  return (
    <>
      <TC raw={cycles / TC_UNIT} dp={2} />
      {unit && ' TC'}
    </>
  );
}

interface NextProjection {
  text: string;
  title: string;
  color?: string;
  faint?: boolean;
}

// Projected next top-up from the burn rate, current balance and `min` threshold.
// Order matters: `estDaysToTopUp` collapses several distinct situations into
// null, and suspension / no-readings must be reported ahead of them.
function nextTopUpProjection(p: NextTopUpProps, nowMs: number): NextProjection {
  if (p.suspended) return { text: '—', title: 'suspended — top-ups paused', faint: true };
  if (p.cur === null) return { text: '—', title: 'no readings yet', faint: true };
  if (p.estDays === 0) return { text: 'due now', title: 'below threshold', color: 'var(--crit)' };
  // Both a still-measuring and a genuinely idle canister estimate to null, but
  // they mean opposite things — "we don't know yet" vs "it isn't burning". Only
  // the latter may claim stability.
  if (p.cycles === null) return { text: '—', title: 'measuring — needs ≥1 day of history', faint: true };
  if (p.estDays === null) return { text: 'stable', title: 'no burn observed in the last 7 days', faint: true };
  // A tiny-but-nonzero burn projects a date past JS's max Date, which makes
  // fmtDate throw "Invalid time value" — cap it into the same "stable" reading.
  if (p.estDays > MAX_RUNWAY_DAYS) return { text: 'stable', title: 'beyond 100 years at current burn', faint: true };
  const atMs = nowMs + p.estDays * DAY_MS;
  // Warn at the same ≤3 days healthStatus uses, so this can't contradict the dot.
  return {
    text: `in ${fmtUntil(atMs, nowMs)}`,
    title: `~${fmtDate(atMs)}`,
    color: p.estDays <= 3 ? 'var(--warn)' : undefined,
  };
}

export interface NextTopUpProps {
  suspended: boolean;
  cur: bigint | null;
  cycles: number | null; // burn per day, in cycles; null while "measuring"
  estDays: number | null; // estDaysToTopUp(cur, min, cycles)
}

export function NextTopUp({ nowMs, ...p }: NextTopUpProps & { nowMs: number }) {
  const proj = nextTopUpProjection(p, nowMs);
  return (
    <span className={proj.faint ? 'faint' : ''} style={{ color: proj.color }} title={proj.title}>
      {proj.text}
    </span>
  );
}

export function StatusBadge({ status, dot = true }: { status: Status; dot?: boolean }) {
  const cls = statusClass(status);
  return (
    <span className={`badge ${cls}`}>
      {dot && (
        <span
          className={`dot ${status === 'suspended' || status === 'unknown' ? '' : cls}`}
          style={{ width: 6, height: 6, boxShadow: 'none' }}
        />
      )}
      {STATUS_LABEL[status] || status}
    </span>
  );
}

// Consecutive failed servicing attempts. Deliberately separate from
// `StatusBadge`: `healthStatus()` is derived from cycle balance alone and knows
// nothing about top-ups. Rendered while suspended too — a 5/5 chip beside a
// Suspended badge is what explains a suspension the user did not set.
export function FailureChip({ count, max }: { count: number; max: number }) {
  if (count <= 0) return null;
  const label = max > 0 ? `${count}/${max} failed` : `${count} failed`;
  return (
    <span
      title={
        max > 0
          ? `${count} consecutive failed checks — auto-suspends at ${max}`
          : `${count} consecutive failed checks`
      }
      style={{
        fontSize: 9.5,
        fontWeight: 600,
        padding: '1px 6px',
        borderRadius: 5,
        border: '1px solid var(--crit)',
        color: 'var(--crit)',
        whiteSpace: 'nowrap',
        flex: 'none',
        display: 'inline-flex',
        alignItems: 'center',
        gap: 3,
      }}
    >
      <Icon name="x" size={9} />
      {label}
    </span>
  );
}

export function IdTag({
  id,
  name,
  copyable = true,
}: {
  id: string;
  name?: ReactNode;
  copyable?: boolean;
}) {
  const [copied, setCopied] = useState(false);
  const copy = (e: React.MouseEvent) => {
    e.stopPropagation();
    navigator.clipboard
      ?.writeText(id)
      .then(() => {
        setCopied(true);
        setTimeout(() => setCopied(false), 1100);
      })
      .catch(() => {});
  };
  return (
    <span style={{ display: 'inline-flex', alignItems: 'center', gap: 7, minWidth: 0 }}>
      {name && <span style={{ fontWeight: 600, fontSize: 13 }}>{name}</span>}
      <span className="mono" style={{ fontSize: 12, color: name ? 'var(--text-2)' : 'var(--text)' }} title={id}>
        {fmtPid(id)}
      </span>
      {copyable && (
        <button
          className="iconbtn"
          style={{ width: 22, height: 22, border: 'none', background: 'transparent' }}
          onClick={copy}
          title="Copy id"
        >
          <Icon name={copied ? 'check' : 'copy'} size={12} style={{ color: copied ? 'var(--accent-ink)' : 'var(--text-2)' }} />
        </button>
      )}
    </span>
  );
}

// Truncated pid + an always-visible copy button that writes the FULL id to the
// clipboard (table-cell variant of IdTag, without the optional name slot).
export function CopyId({
  id,
  head = 5,
  tail = 3,
  size = 11.5,
  faint = false,
}: {
  id: string;
  head?: number;
  tail?: number;
  size?: number;
  faint?: boolean;
}) {
  const [copied, setCopied] = useState(false);
  const copy = (e: React.MouseEvent) => {
    e.stopPropagation();
    navigator.clipboard
      ?.writeText(id)
      .then(() => {
        setCopied(true);
        setTimeout(() => setCopied(false), 1100);
      })
      .catch(() => {});
  };
  return (
    <span style={{ display: 'inline-flex', alignItems: 'center', gap: 5, minWidth: 0 }}>
      <span className={faint ? 'mono faint' : 'mono'} style={{ fontSize: size }} title={id}>
        {fmtPid(id, head, tail)}
      </span>
      <button
        className="iconbtn"
        style={{ width: 20, height: 20, border: 'none', background: 'transparent', flex: 'none' }}
        onClick={copy}
        title="Copy id"
      >
        <Icon name={copied ? 'check' : 'copy'} size={11} style={{ color: copied ? 'var(--accent-ink)' : 'var(--text-2)' }} />
      </button>
    </span>
  );
}

// The fully-surfaced, more-technical tail of an error: visibly separated into
// its own block and de-emphasized (muted small mono), so it reads as secondary
// to the friendly message above it.
export function ErrorDetail({ detail }: { detail: string }) {
  return (
    <div
      className="panel mono"
      style={{
        background: 'var(--bg-2)',
        color: 'var(--text-2)',
        padding: '8px 10px',
        fontSize: 11,
        overflowWrap: 'anywhere',
        whiteSpace: 'pre-wrap',
        maxHeight: '40vh',
        overflowY: 'auto',
      }}
    >
      {detail}
    </div>
  );
}

// Friendly message stacked over its optional de-emphasized technical detail.
// Drop-in for inline error slots (Field `error`, toasts, status hints).
export function ErrorText({ error }: { error: UserError }) {
  return (
    <div style={{ display: 'grid', gap: 4, minWidth: 0 }}>
      <span>{error.message}</span>
      {error.detail && <ErrorDetail detail={error.detail} />}
    </div>
  );
}

// Inline error message for modal/form bodies, with an optional de-emphasized
// technical detail and an optional copyable shell command that fixes the
// problem.
export function ErrorHint({ message, detail, command }: { message: ReactNode; detail?: string; command?: string }) {
  const [copied, setCopied] = useState(false);
  const copy = () => {
    if (!command) return;
    navigator.clipboard
      ?.writeText(command)
      .then(() => {
        setCopied(true);
        setTimeout(() => setCopied(false), 1100);
      })
      .catch(() => {});
  };
  return (
    <div className="hint" style={{ color: 'var(--crit)', display: 'grid', gap: 8 }}>
      <span>{message}</span>
      {detail && <ErrorDetail detail={detail} />}
      {command && (
        <div
          className="panel mono"
          style={{
            background: 'var(--bg-2)',
            color: 'var(--text-1)',
            padding: '8px 10px',
            fontSize: 11.5,
            display: 'flex',
            alignItems: 'center',
            gap: 8,
            overflowWrap: 'anywhere',
          }}
        >
          <span style={{ flex: 1, userSelect: 'all' }}>{command}</span>
          <button
            className="iconbtn"
            style={{ width: 22, height: 22, border: 'none', background: 'transparent', flex: 'none' }}
            onClick={copy}
            title="Copy command"
          >
            <Icon name={copied ? 'check' : 'copy'} size={12} style={{ color: copied ? 'var(--accent-ink)' : 'var(--text-2)' }} />
          </button>
        </div>
      )}
    </div>
  );
}

export function Field({
  label,
  hint,
  children,
  error,
}: {
  label?: ReactNode;
  hint?: ReactNode;
  children?: ReactNode;
  error?: ReactNode;
}) {
  return (
    <div className="field">
      {label && <label>{label}</label>}
      {children}
      {error ? <div className="hint" style={{ color: 'var(--crit)' }}>{error}</div> : hint && <div className="hint">{hint}</div>}
    </div>
  );
}

export function Modal({
  title,
  eyebrow,
  onClose,
  children,
  footer,
  width = 460,
}: {
  title: ReactNode;
  eyebrow?: ReactNode;
  onClose?: () => void;
  children?: ReactNode;
  footer?: ReactNode;
  width?: number;
}) {
  useEffect(() => {
    const h = (e: KeyboardEvent) => {
      if (e.key === 'Escape') onClose?.();
    };
    window.addEventListener('keydown', h);
    return () => window.removeEventListener('keydown', h);
  }, [onClose]);
  return (
    <div className="scrim" onMouseDown={onClose}>
      <div className="modal" style={{ maxWidth: width }} onMouseDown={(e) => e.stopPropagation()}>
        <header className="panel-head">
          <div>
            {eyebrow && <div className="eyebrow" style={{ marginBottom: 2 }}>{eyebrow}</div>}
            <div className="h2">{title}</div>
          </div>
          <button className="iconbtn" style={{ marginLeft: 'auto' }} onClick={onClose}>
            <Icon name="x" size={15} />
          </button>
        </header>
        <div className="panel-body">{children}</div>
        {footer && (
          <div
            className="panel-head"
            style={{ borderBottom: 'none', borderTop: '1px solid var(--border)', justifyContent: 'flex-end' }}
          >
            {footer}
          </div>
        )}
      </div>
    </div>
  );
}

export interface TabSpec {
  id: string;
  label: ReactNode;
  count?: number;
}

export function Tabs({ tabs, active, onChange }: { tabs: TabSpec[]; active: string; onChange: (id: string) => void }) {
  return (
    <div style={{ display: 'flex', gap: 2, borderBottom: '1px solid var(--border)' }}>
      {tabs.map((t) => (
        <button
          key={t.id}
          onClick={() => onChange(t.id)}
          style={{
            background: 'none',
            border: 'none',
            padding: '10px 14px',
            fontSize: 13,
            fontWeight: 500,
            color: active === t.id ? 'var(--text)' : 'var(--text-1)',
            position: 'relative',
            marginBottom: -1,
            borderBottom: active === t.id ? '2px solid var(--accent)' : '2px solid transparent',
          }}
        >
          {t.label}
          {t.count !== undefined && <span className="mono faint" style={{ marginLeft: 6, fontSize: 11 }}>{t.count}</span>}
        </button>
      ))}
    </div>
  );
}

export interface SegOption<T extends string> {
  value: T;
  label?: ReactNode;
  icon?: IconName;
}

export function Seg<T extends string>({
  options,
  value,
  onChange,
}: {
  options: SegOption<T>[];
  value: T;
  onChange: (v: T) => void;
}) {
  return (
    <div className="seg">
      {options.map((o) => (
        <button key={o.value} className={value === o.value ? 'on' : ''} onClick={() => onChange(o.value)}>
          {o.icon && <Icon name={o.icon} size={13} className="ico" />}
          {o.label}
        </button>
      ))}
    </div>
  );
}

export function Empty({ icon = 'canisters', title, children }: { icon?: IconName; title: ReactNode; children?: ReactNode }) {
  return (
    <div style={{ textAlign: 'center', padding: '44px 20px', color: 'var(--text-2)' }}>
      <div
        style={{
          width: 44,
          height: 44,
          borderRadius: 10,
          border: '1px solid var(--border)',
          display: 'grid',
          placeItems: 'center',
          margin: '0 auto 12px',
          background: 'var(--panel-2)',
        }}
      >
        <Icon name={icon} size={20} />
      </div>
      <div style={{ color: 'var(--text-1)', fontWeight: 600, fontSize: 14, marginBottom: 4 }}>{title}</div>
      <div style={{ fontSize: 12.5, maxWidth: 320, margin: '0 auto' }}>{children}</div>
    </div>
  );
}

export function KV({ k, children, mono = true }: { k: ReactNode; children?: ReactNode; mono?: boolean }) {
  return (
    <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'baseline', gap: 16, padding: '7px 0' }}>
      <span className="faint" style={{ fontSize: 12 }}>{k}</span>
      <span className={mono ? 'mono' : ''} style={{ fontSize: 12.5, textAlign: 'right' }}>{children}</span>
    </div>
  );
}

export const PAGE_SIZES = [10, 20, 50, 100];

// Footer page controls: total, rows-per-page, "X–Y of N", prev/next. Rendered
// as a panel-head so it reads as the closing rule of a flush table panel.
// `page` is 0-based and assumed already clamped — the caller owns the clamp
// because it also owns the fetch.
export function Pager({
  total,
  page,
  pageSize,
  onPage,
  onPageSize,
  unit = 'record',
  busy = false,
}: {
  total: number;
  page: number;
  pageSize: number;
  onPage: (page: number) => void;
  onPageSize: (size: number) => void;
  unit?: string;
  busy?: boolean;
}) {
  const pageCount = Math.max(1, Math.ceil(total / pageSize));
  const start = page * pageSize;
  const first = total === 0 ? 0 : start + 1;
  const last = Math.min(start + pageSize, total);
  return (
    <div className="panel-head" style={{ borderBottom: 'none', borderTop: '1px solid var(--border)', gap: 12 }}>
      <span className="mono faint" style={{ fontSize: 11 }}>
        {total} {unit}{total === 1 ? '' : 's'}
      </span>
      <label className="mono faint" style={{ fontSize: 11, display: 'inline-flex', alignItems: 'center', gap: 6 }}>
        Rows
        <select
          className="input mono"
          style={{ height: 26, fontSize: 11.5, width: 64 }}
          value={pageSize}
          onChange={(e) => onPageSize(Number(e.target.value))}
        >
          {PAGE_SIZES.map((n) => (
            <option key={n} value={n}>{n}</option>
          ))}
        </select>
      </label>
      <div style={{ marginLeft: 'auto', display: 'flex', alignItems: 'center', gap: 8 }}>
        <span className="mono faint" style={{ fontSize: 11 }}>
          {first}–{last}
        </span>
        <button
          className="iconbtn"
          style={{ width: 26, height: 26, opacity: page === 0 || busy ? 0.4 : 1 }}
          disabled={page === 0 || busy}
          onClick={() => onPage(Math.max(0, page - 1))}
          title="Previous page"
        >
          <Icon name="chevronR" size={14} style={{ transform: 'rotate(180deg)' }} />
        </button>
        <button
          className="iconbtn"
          style={{ width: 26, height: 26, opacity: page >= pageCount - 1 || busy ? 0.4 : 1 }}
          disabled={page >= pageCount - 1 || busy}
          onClick={() => onPage(Math.min(pageCount - 1, page + 1))}
          title="Next page"
        >
          <Icon name="chevronR" size={14} />
        </button>
      </div>
    </div>
  );
}

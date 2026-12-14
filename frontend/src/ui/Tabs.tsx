import type { ReactNode } from "react";

// ---------------------------------------------------------------------------
// Tabs — single shared tab/segmented-control pattern for the whole app.
// One consistent look (rounded pills, brand-blue active by default), with
// optional per-tab icon. Use everywhere that previously hand-rolled
// "active class = bg-[#0475BB] white" snippets.
// ---------------------------------------------------------------------------

export interface TabDef<T extends string = string> {
  id: T;
  label: string;
  icon?: ReactNode;
  /** Optional right-side annotation (count, badge). */
  trailing?: ReactNode;
}

interface TabsProps<T extends string = string> {
  value: T;
  onChange: (next: T) => void;
  tabs: TabDef<T>[];
  /**
   * Active-tab accent color:
   *  - "primary"   → brand-blue  (default, for information-selection)
   *  - "secondary" → brand-red   (for destructive/primary-action selection)
   *  - "accent"    → purple    (for tertiary model-reference views)
   */
  variant?: "primary" | "secondary" | "accent";
  /** "md" (default) = 7/14 px padding; "sm" = tighter 6/12 px. */
  size?: "sm" | "md";
  className?: string;
  /** If true, lay out one full-width segmented-control row instead of free pills. */
  segmented?: boolean;
}

const activeBg: Record<NonNullable<TabsProps["variant"]>, string> = {
  primary:   "bg-brand-blue text-white shadow-sm",
  secondary: "bg-brand-red text-white shadow-sm",
  accent:    "bg-purple-600 text-white shadow-sm",
};

export function Tabs<T extends string = string>({
  value,
  onChange,
  tabs,
  variant = "primary",
  size = "md",
  className = "",
  segmented = false,
}: TabsProps<T>) {
  const sizeCls = size === "sm" ? "px-2.5 py-1 text-[11px] gap-1" : "px-3 py-1.5 text-xs gap-1.5";

  if (segmented) {
    return (
      <div
        className={`inline-flex items-stretch rounded-lg border border-[var(--sp-border)] overflow-hidden bg-[var(--sp-bg-secondary)] ${className}`}
        role="tablist"
      >
        {tabs.map((t) => {
          const active = t.id === value;
          return (
            <button
              key={t.id}
              role="tab"
              aria-selected={active}
              onClick={() => onChange(t.id)}
              className={`
                flex items-center justify-center font-semibold transition-colors
                ${sizeCls}
                ${active ? activeBg[variant] : "text-[var(--sp-text-secondary)] hover:bg-[var(--sp-bg-secondary)]"}
              `.trim()}
            >
              {t.icon}
              <span>{t.label}</span>
              {t.trailing}
            </button>
          );
        })}
      </div>
    );
  }

  return (
    <div className={`flex flex-wrap gap-1 ${className}`} role="tablist">
      {tabs.map((t) => {
        const active = t.id === value;
        return (
          <button
            key={t.id}
            role="tab"
            aria-selected={active}
            onClick={() => onChange(t.id)}
            className={`
              inline-flex items-center font-semibold rounded-md transition-colors
              ${sizeCls}
              ${active
                ? activeBg[variant]
                : "bg-[var(--sp-bg-secondary)] text-[var(--sp-text-secondary)] hover:bg-[var(--sp-bg-secondary)]"}
            `.trim()}
          >
            {t.icon}
            <span>{t.label}</span>
            {t.trailing}
          </button>
        );
      })}
    </div>
  );
}

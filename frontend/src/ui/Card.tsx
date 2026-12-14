import { type ReactNode } from "react";

// ---------------------------------------------------------------------------
// Card — canonical wrapper for all page content blocks in the SPECTRAL
// design system. Mirrors the legacy brand design language:
//   - `rounded-xl` corners
//   - 1-pixel border in `--sp-card-border` / `--st-border`
//   - `--sp-card-bg` background so light and dark modes theme-switch together
//   - `shadow-sm` ambient lift
//   - optional 4-pixel left accent stripe via `borderColor` prop, using the
//     canonical sms-* token palette (red / blue / success / warning / purple)
// Keep this component the single source of truth — do NOT restyle cards
// inline in step pages.
// ---------------------------------------------------------------------------

interface CardProps {
  children: ReactNode;
  title?: string;
  subtitle?: string;
  action?: ReactNode;
  borderColor?: "red" | "blue" | "green" | "amber" | "purple" | "none";
  className?: string;
}

const borderAccent: Record<NonNullable<CardProps["borderColor"]>, string> = {
  red:    "border-l-4 border-l-brand-red",
  blue:   "border-l-4 border-l-brand-blue",
  green:  "border-l-4 border-l-sms-success",
  amber:  "border-l-4 border-l-sms-warning",
  purple: "border-l-4 border-l-purple-500",
  none:   "",
};

export function Card({
  children,
  title,
  subtitle,
  action,
  borderColor = "none",
  className = "",
}: CardProps) {
  return (
    <div
      className={`
        rounded-xl border shadow-sm
        bg-[var(--sp-card-bg)]
        border-[var(--sp-card-border)]
        ${borderAccent[borderColor]}
        ${className}
      `.trim()}
    >
      {(title || action) && (
        <div className="flex items-center justify-between gap-3 px-4 pt-3 pb-2 border-b border-[var(--sp-card-border)]">
          <div className="min-w-0">
            {title && <h3 className="font-semibold text-sm text-[var(--sp-text-primary)] truncate">{title}</h3>}
            {subtitle && <p className="text-xs text-[var(--sp-text-muted)] mt-0.5">{subtitle}</p>}
          </div>
          {action && <div className="shrink-0">{action}</div>}
        </div>
      )}
      <div className="p-4">{children}</div>
    </div>
  );
}

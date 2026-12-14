// ---------------------------------------------------------------------------
// Badge — inline status pill. All brand-color variants (primary / secondary,
// formerly `mode1` / `mode4`) resolve to `sms-*` tokens for consistency.
// ---------------------------------------------------------------------------

type BadgeVariant =
  | "default"
  | "success"
  | "warning"
  | "error"
  | "info"
  /** brand brand primary (red). Back-compat alias for legacy "mode4" usage. */
  | "primary"
  /** brand brand secondary (blue). Back-compat alias for legacy "mode1" usage. */
  | "secondary"
  | "mode1"
  | "mode2"
  | "mode3"
  | "mode4"
  | "mode5";

interface BadgeProps {
  variant?: BadgeVariant;
  children: React.ReactNode;
  className?: string;
}

const variantClasses: Record<BadgeVariant, string> = {
  default:   "bg-[var(--sp-bg-secondary)] text-[var(--sp-text-secondary)]",
  success:   "bg-sms-success/10 text-sms-success",
  warning:   "bg-sms-warning/15 text-sms-warning",
  error:     "bg-sms-error/10 text-sms-error",
  info:      "bg-brand-blue/10 text-brand-blue",
  primary:   "bg-brand-red/10 text-brand-red",
  secondary: "bg-brand-blue/10 text-brand-blue",

  // Mode tokens preserved for existing operating-mode references
  mode1: "bg-brand-blue/15 text-brand-blue",
  mode2: "bg-sky-500/15 text-sky-600 dark:text-sky-400",
  mode3: "bg-orange-500/15 text-orange-600 dark:text-orange-400",
  mode4: "bg-brand-red/15 text-brand-red",
  mode5: "bg-rose-500/15 text-rose-600 dark:text-rose-400",
};

export function Badge({ variant = "default", children, className = "" }: BadgeProps) {
  return (
    <span
      className={`inline-flex items-center gap-1 rounded-full px-2.5 py-0.5 text-[10px] font-semibold ${variantClasses[variant]} ${className}`}
    >
      {children}
    </span>
  );
}

import { type ButtonHTMLAttributes, type ReactNode } from "react";

// ---------------------------------------------------------------------------
// Button — SPECTRAL canonical button. All variants reference `sms-*`
// Tailwind tokens (defined in `index.css @theme`) rather than raw hex so the
// brand palette stays consistent across the app.
// ---------------------------------------------------------------------------

type Variant = "primary" | "secondary" | "ghost" | "danger";
type Size = "sm" | "md" | "lg";

interface ButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: Variant;
  size?: Size;
  loading?: boolean;
  children: ReactNode;
}

const variantClasses: Record<Variant, string> = {
  primary:   "bg-brand-red text-white hover:bg-brand-red-dark focus:ring-brand-red/50 shadow-sm",
  secondary: "bg-brand-blue text-white hover:bg-brand-blue-dark focus:ring-brand-blue/50 shadow-sm",
  ghost:     "bg-transparent text-[var(--sp-text-secondary)] hover:bg-[var(--sp-bg-secondary)] focus:ring-brand-blue/30",
  danger:    "bg-sms-error text-white hover:bg-red-600 focus:ring-sms-error/50 shadow-sm",
};

const sizeClasses: Record<Size, string> = {
  sm: "px-3 py-1.5 text-xs gap-1.5",
  md: "px-4 py-2 text-sm gap-2",
  lg: "px-6 py-3 text-base gap-2.5",
};

export function Button({
  variant = "primary",
  size = "md",
  loading,
  children,
  className = "",
  disabled,
  ...props
}: ButtonProps) {
  return (
    <button
      className={`
        inline-flex items-center justify-center rounded-lg font-semibold
        transition-colors focus:outline-none focus:ring-2 focus:ring-offset-2
        disabled:opacity-50 disabled:cursor-not-allowed
        ${variantClasses[variant]} ${sizeClasses[size]} ${className}
      `.trim()}
      disabled={disabled || loading}
      {...props}
    >
      {loading && <Spinner />}
      {children}
    </button>
  );
}

function Spinner() {
  return (
    <svg className="animate-spin h-4 w-4" fill="none" viewBox="0 0 24 24">
      <circle className="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" strokeWidth="4" />
      <path className="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4z" />
    </svg>
  );
}

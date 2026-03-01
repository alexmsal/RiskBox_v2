import { Shield, UserPlus } from "lucide-react";

export default function RegisterPage() {
  return (
    <div className="flex flex-col items-center gap-6">
      <div className="flex items-center gap-2">
        <Shield className="h-8 w-8 text-primary" />
        <span className="text-2xl font-bold text-foreground">RiskBox</span>
      </div>
      <div className="flex flex-col items-center gap-4 rounded-lg border border-border bg-card p-8 w-full">
        <UserPlus className="h-12 w-12 text-muted-foreground" />
        <h1 className="text-xl font-bold text-foreground">Регистрация</h1>
        <p className="text-muted-foreground text-center">Coming in Block 2</p>
      </div>
    </div>
  );
}

import { LayoutDashboard } from "lucide-react";

export default function DashboardPage() {
  return (
    <div className="flex flex-col items-center justify-center gap-4 py-20">
      <LayoutDashboard className="h-16 w-16 text-muted-foreground" />
      <h1 className="text-2xl font-bold text-foreground">Дашборд</h1>
      <p className="text-muted-foreground">Coming in Block 4</p>
    </div>
  );
}

import { Activity } from "lucide-react";

export default function KriPage() {
  return (
    <div className="flex flex-col items-center justify-center gap-4 py-20">
      <Activity className="h-16 w-16 text-muted-foreground" />
      <h1 className="text-2xl font-bold text-foreground">
        Ключевые индикаторы риска
      </h1>
      <p className="text-muted-foreground">Coming in Block 4</p>
    </div>
  );
}

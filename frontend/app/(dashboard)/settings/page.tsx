import { Settings } from "lucide-react";

export default function SettingsPage() {
  return (
    <div className="flex flex-col items-center justify-center gap-4 py-20">
      <Settings className="h-16 w-16 text-muted-foreground" />
      <h1 className="text-2xl font-bold text-foreground">Настройки</h1>
      <p className="text-muted-foreground">Coming in Block 2</p>
    </div>
  );
}

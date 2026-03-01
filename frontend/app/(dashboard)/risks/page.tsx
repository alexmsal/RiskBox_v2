import { Shield } from "lucide-react";

export default function RisksPage() {
  return (
    <div className="flex flex-col items-center justify-center gap-4 py-20">
      <Shield className="h-16 w-16 text-muted-foreground" />
      <h1 className="text-2xl font-bold text-foreground">Реестр рисков</h1>
      <p className="text-muted-foreground">Coming in Block 3</p>
    </div>
  );
}

import { FileText } from "lucide-react";

export default function ReportsPage() {
  return (
    <div className="flex flex-col items-center justify-center gap-4 py-20">
      <FileText className="h-16 w-16 text-muted-foreground" />
      <h1 className="text-2xl font-bold text-foreground">Отчёты</h1>
      <p className="text-muted-foreground">Coming in Block 5</p>
    </div>
  );
}

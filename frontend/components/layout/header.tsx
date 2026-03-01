"use client";

import { Moon, Sun, User, Settings, LogOut, Menu } from "lucide-react";
import { useTheme } from "next-themes";
import { useState, useRef, useEffect } from "react";
import { Breadcrumbs } from "./breadcrumbs";
import { cn } from "@/lib/utils/cn";

interface HeaderProps {
  onMenuClick: () => void;
}

export function Header({ onMenuClick }: HeaderProps) {
  const { theme, setTheme } = useTheme();
  const [userMenuOpen, setUserMenuOpen] = useState(false);
  const menuRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    function handleClickOutside(event: MouseEvent) {
      if (menuRef.current && !menuRef.current.contains(event.target as Node)) {
        setUserMenuOpen(false);
      }
    }
    document.addEventListener("mousedown", handleClickOutside);
    return () => document.removeEventListener("mousedown", handleClickOutside);
  }, []);

  return (
    <header className="flex h-16 items-center justify-between border-b border-border bg-card px-4 lg:px-6">
      <div className="flex items-center gap-4">
        <button
          onClick={onMenuClick}
          className="rounded-md p-2 text-muted-foreground hover:bg-muted hover:text-foreground lg:hidden"
        >
          <Menu className="h-5 w-5" />
        </button>
        <Breadcrumbs />
      </div>

      <div className="flex items-center gap-2">
        <span className="hidden text-sm text-muted-foreground md:block">
          ООО Тест-Компания
        </span>

        <button
          onClick={() => setTheme(theme === "dark" ? "light" : "dark")}
          className="rounded-md p-2 text-muted-foreground hover:bg-muted hover:text-foreground"
          title="Переключить тему"
        >
          {theme === "dark" ? (
            <Sun className="h-5 w-5" />
          ) : (
            <Moon className="h-5 w-5" />
          )}
        </button>

        <div className="relative" ref={menuRef}>
          <button
            onClick={() => setUserMenuOpen(!userMenuOpen)}
            className="flex items-center gap-2 rounded-md p-2 text-muted-foreground hover:bg-muted hover:text-foreground"
          >
            <div className="flex h-8 w-8 items-center justify-center rounded-full bg-primary/10 text-primary">
              <User className="h-4 w-4" />
            </div>
          </button>

          {userMenuOpen && (
            <div className="absolute right-0 top-full mt-1 w-48 rounded-md border border-border bg-card py-1 shadow-lg">
              <button className="flex w-full items-center gap-2 px-4 py-2 text-sm text-foreground hover:bg-muted">
                <User className="h-4 w-4" />
                Профиль
              </button>
              <button className="flex w-full items-center gap-2 px-4 py-2 text-sm text-foreground hover:bg-muted">
                <Settings className="h-4 w-4" />
                Настройки
              </button>
              <div className="my-1 border-t border-border" />
              <button className="flex w-full items-center gap-2 px-4 py-2 text-sm text-danger hover:bg-muted">
                <LogOut className="h-4 w-4" />
                Выход
              </button>
            </div>
          )}
        </div>
      </div>
    </header>
  );
}

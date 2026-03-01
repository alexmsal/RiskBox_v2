"use client";

import { useMemo } from "react";

type Role = "admin" | "risk_manager" | "auditor" | "viewer";

interface Permissions {
  canCreateRisk: boolean;
  canEditRisk: boolean;
  canDeleteRisk: boolean;
  canManageUsers: boolean;
  canExportReports: boolean;
  canEditSettings: boolean;
  canViewAuditLog: boolean;
}

const ROLE_PERMISSIONS: Record<Role, Permissions> = {
  admin: {
    canCreateRisk: true,
    canEditRisk: true,
    canDeleteRisk: true,
    canManageUsers: true,
    canExportReports: true,
    canEditSettings: true,
    canViewAuditLog: true,
  },
  risk_manager: {
    canCreateRisk: true,
    canEditRisk: true,
    canDeleteRisk: false,
    canManageUsers: false,
    canExportReports: true,
    canEditSettings: false,
    canViewAuditLog: true,
  },
  auditor: {
    canCreateRisk: false,
    canEditRisk: false,
    canDeleteRisk: false,
    canManageUsers: false,
    canExportReports: true,
    canEditSettings: false,
    canViewAuditLog: true,
  },
  viewer: {
    canCreateRisk: false,
    canEditRisk: false,
    canDeleteRisk: false,
    canManageUsers: false,
    canExportReports: false,
    canEditSettings: false,
    canViewAuditLog: false,
  },
};

export function usePermissions(role: Role | null): Permissions {
  return useMemo(() => {
    if (!role) {
      return ROLE_PERMISSIONS.viewer;
    }
    return ROLE_PERMISSIONS[role] ?? ROLE_PERMISSIONS.viewer;
  }, [role]);
}

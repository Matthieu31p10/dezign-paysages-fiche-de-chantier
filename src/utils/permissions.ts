import { PermissionLevel, Permission, SYSTEM_PERMISSIONS } from '@/types/permissions';

export const getHighestRole = (roles: string[]): PermissionLevel => {
  return (['admin', 'manager', 'user', 'readonly'] as PermissionLevel[]).find(role => roles.includes(role)) || 'readonly';
};

export const getRoutePermission = (pathname: string): string | undefined => {
  if (pathname === '/settings' || pathname.startsWith('/settings/')) return 'settings.manage';
  if (pathname === '/phase4' || pathname.startsWith('/phase4/')) return 'system.admin';
  if (pathname === '/projects/new') return 'projects.create';
  if (/^\/projects\/[^/]+\/edit\/?$/.test(pathname)) return 'projects.edit';
  if (pathname.startsWith('/projects')) return 'projects.view';
  if (pathname === '/worklogs/new') return 'worklogs.create';
  if (/^\/worklogs\/[^/]+\/edit\/?$/.test(pathname)) return 'worklogs.edit';
  if (pathname.startsWith('/worklogs')) return 'worklogs.view';
  if (pathname === '/blank-worksheets/new') return 'blanklogs.create';
  if (pathname.startsWith('/blank-worksheets')) return 'blanklogs.view';
  if (pathname.startsWith('/passages')) return 'schedule.view';
  if (pathname.startsWith('/reports') || pathname.startsWith('/analytics')) return 'reports.view';
  return pathname === '/' ? 'projects.view' : undefined;
};

/**
 * Vérifie si un niveau de permission est suffisant pour une permission donnée
 */
export const hasPermissionLevel = (userLevel: PermissionLevel, requiredLevel: PermissionLevel): boolean => {
  const levels: Record<PermissionLevel, number> = {
    'readonly': 0,
    'user': 1,
    'manager': 2,
    'admin': 3
  };
  
  return levels[userLevel] >= levels[requiredLevel];
};

/**
 * Vérifie si un utilisateur a une permission spécifique
 */
export const checkPermission = (
  permission: Permission,
  userLevel: PermissionLevel,
  customPermissions?: Record<string, boolean>,
  restrictions?: string[]
): boolean => {
  // Vérification des restrictions explicites
  if (restrictions?.includes(permission.id)) {
    return false;
  }

  // Custom preferences can restrict, never grant privileges beyond the Cloud role.
  if (customPermissions?.[permission.id] === false) return false;

  // Vérification du mode développement
  if (permission.isDevelopment && !import.meta.env.DEV) {
    return false;
  }

  // Vérification des droits système admin
  if (permission.isSystemAdmin && userLevel !== 'admin') {
    return false;
  }

  // Vérification du niveau de permission
  return hasPermissionLevel(userLevel, permission.requiredLevel);
};

/**
 * Obtient toutes les permissions disponibles pour un utilisateur
 */
export const getUserAvailablePermissions = (
  userLevel: PermissionLevel,
  customPermissions?: Record<string, boolean>,
  restrictions?: string[]
): Permission[] => {
  return SYSTEM_PERMISSIONS.filter(permission => 
    checkPermission(permission, userLevel, customPermissions, restrictions)
  );
};

/**
 * Obtient les permissions par catégorie
 */
export const getPermissionsByCategory = (permissions: Permission[]) => {
  return permissions.reduce((acc, permission) => {
    if (!acc[permission.category]) {
      acc[permission.category] = [];
    }
    acc[permission.category].push(permission);
    return acc;
  }, {} as Record<string, Permission[]>);
};

/**
 * Trouve une permission par son ID
 */
export const findPermission = (permissionId: string): Permission | undefined => {
  return SYSTEM_PERMISSIONS.find(p => p.id === permissionId);
};
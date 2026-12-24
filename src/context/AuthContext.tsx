import React, { createContext, useContext } from 'react';
import { User, UserRole } from '@/types/models';
import { AuthContextType } from './types';
import { useCloudAuth } from './CloudAuthContext';
import { useCurrentIdentity } from '@/hooks/useCurrentIdentity';
import { findPermission, checkPermission, hasPermissionLevel } from '@/utils/permissions';
import { toast } from 'sonner';

const AuthContext = createContext<AuthContextType | undefined>(undefined);

export const AuthProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const { user, signIn, signOut } = useCloudAuth();
  const { data: identity, loading: permissionsLoading, error: identityError } = useCurrentIdentity();

  const metadata = user?.user_metadata;
  const profile = identity?.profile;
  const name = [profile?.first_name ?? metadata?.first_name, profile?.last_name ?? metadata?.last_name]
    .filter(Boolean).join(' ').trim();
  const role = identity?.role;
  const currentUser: User | null = user ? {
    id: user.id,
    username: user.email || '',
    email: user.email || '',
    password: '',
    name: name || metadata?.full_name || user.email || 'Utilisateur',
    createdAt: new Date(user.created_at),
    role: role === 'admin' || role === 'manager' || role === 'user' ? role : 'readonly',
    permissions: (profile?.permissions || {}) as Record<string, boolean>,
  } : null;

  const login = async (email: string, password: string) => {
    const { error } = await signIn(email, password);
    return !error;
  };
  const logout = async () => {
    const { error } = await signOut();
    if (error) {
      toast.error('La déconnexion a échoué. Veuillez réessayer.');
      return false;
    }
    localStorage.removeItem('authState');
    return true;
  };
  const canUserAccess = (required: string) => {
    if (!currentUser || permissionsLoading || identityError || !identity?.hasAssignedRole) return false;
    if (['admin', 'manager', 'user', 'readonly'].includes(required)) {
      return hasPermissionLevel(currentUser.role, required as UserRole);
    }
    const category = required === 'blanksheets' ? 'blanklogs' : required;
    const permission = findPermission(`${category}.view`);
    return !!permission && checkPermission(permission, currentUser.role);
  };
  // Retired local account actions must never report a fictitious Cloud save.
  const unsupportedUserChange = (): never => {
    throw new Error('La gestion des comptes locaux est désactivée. Utilisez la gestion des comptes Lovable Cloud.');
  };

  return <AuthContext.Provider value={{
    auth: { isAuthenticated: !!user, currentUser },
    permissionsLoading, hasAssignedRole: !!identity?.hasAssignedRole && !identityError,
    login, logout, getCurrentUser: () => currentUser, canUserAccess,
    users: currentUser ? [currentUser] : [],
    addUser: unsupportedUserChange, updateUser: unsupportedUserChange,
    deleteUser: unsupportedUserChange, updateUserPermissions: unsupportedUserChange,
  }}>{children}</AuthContext.Provider>;
};

export const useAuth = () => {
  const context = useContext(AuthContext);
  if (!context) throw new Error('useAuth must be used within an AuthProvider');
  return context;
};
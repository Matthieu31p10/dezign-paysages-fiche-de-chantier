import React, { createContext, useContext } from 'react';
import { useQuery } from '@tanstack/react-query';
import { User, UserRole } from '@/types/models';
import { AuthContextType } from './types';
import { useCloudAuth } from './CloudAuthContext';
import { supabase } from '@/integrations/supabase/client';
import { toast } from 'sonner';

const AuthContext = createContext<AuthContextType | undefined>(undefined);

export const AuthProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const { user, signIn, signOut } = useCloudAuth();
  const { data: identity } = useQuery({
    queryKey: ['current-user-profile', user?.id],
    enabled: !!user,
    queryFn: async () => {
      const [profileResult, roleResult] = await Promise.all([
        supabase.from('profiles').select('first_name,last_name,permissions').eq('id', user!.id).maybeSingle(),
        supabase.rpc('get_user_role_secure', { _user_id: user!.id }),
      ]);
      if (profileResult.error) throw profileResult.error;
      if (roleResult.error) throw roleResult.error;
      return { profile: profileResult.data, role: roleResult.data };
    },
  });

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
  const canUserAccess = (requiredRole: UserRole) => !!currentUser && (
    currentUser.role === 'admin' || currentUser.permissions?.[requiredRole] === true
  );
  // Retired local account actions must never report a fictitious Cloud save.
  const unsupportedUserChange = (): never => {
    throw new Error('La gestion des comptes locaux est désactivée. Utilisez la gestion des comptes Lovable Cloud.');
  };

  return <AuthContext.Provider value={{
    auth: { isAuthenticated: !!user, currentUser },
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
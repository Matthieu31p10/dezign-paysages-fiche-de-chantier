import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { supabase } from '@/integrations/supabase/client';
import { toast } from 'sonner';
import { useCurrentIdentity } from './useCurrentIdentity';
import { getHighestRole } from '@/utils/permissions';
import type { User, UserRole } from '@/types/models';
import type { Database } from '@/integrations/supabase/types';

export const useUserManagement = () => {
  const identity = useCurrentIdentity();
  const client = useQueryClient();
  const isAdmin = !identity.loading && identity.data?.hasAssignedRole && identity.data.role === 'admin';
  const query = useQuery({
    queryKey: ['managed-users', identity.user?.id],
    enabled: !!isAdmin,
    queryFn: async () => {
      const profiles: Database['public']['Tables']['profiles']['Row'][] = [];
      const roles: Database['public']['Tables']['user_roles']['Row'][] = [];
      for (let offset = 0; ; ) {
        const { data, error } = await supabase.from('profiles').select('*').order('id').range(offset, offset + 199);
        if (error) throw error;
        if (!data?.length) break;
        profiles.push(...data); offset += data.length;
      }
      for (let offset = 0; ; ) {
        const { data, error } = await supabase.from('user_roles').select('*').order('id').range(offset, offset + 199);
        if (error) throw error;
        if (!data?.length) break;
        roles.push(...data); offset += data.length;
      }
      return profiles.map(profile => {
        const assigned = roles.filter(role => role.user_id === profile.id).map(role => role.role);
        return {
          id: profile.id, username: profile.email || '', email: profile.email || '', password: '',
          name: `${profile.first_name || ''} ${profile.last_name || ''}`.trim(),
          role: getHighestRole(assigned), hasAssignedRole: assigned.length > 0,
          createdAt: new Date(profile.created_at || Date.now()), permissions: {},
        } satisfies User;
      });
    },
  });
  const roleMutation = useMutation({
    mutationFn: async ({ userId, role }: { userId: string; role: UserRole }) => {
      if (!isAdmin) throw new Error('Accès administrateur requis');
      if (!['admin', 'manager', 'user', 'readonly'].includes(role)) throw new Error('Rôle invalide');
      const { error } = await supabase.rpc('set_user_role', { _user_id: userId, _role: role });
      if (error) throw error;
    },
    onSuccess: async () => {
      await Promise.all([
        client.invalidateQueries({ queryKey: ['managed-users'] }),
        client.invalidateQueries({ queryKey: ['current-user-profile'] }),
      ]);
      toast.success('Rôle enregistré dans Lovable Cloud');
    },
    onError: () => toast.error('Le rôle n’a pas pu être enregistré. Vérifiez vos droits et la confirmation du compte.'),
  });
  const updateUserPermissions = async () => {
    throw new Error('Les droits sont définis par le rôle protégé du compte.');
  };
  return {
    users: isAdmin ? query.data || [] : [],
    loading: identity.loading || (!!isAdmin && query.isPending),
    error: query.error?.message || null,
    loadUsers: () => { if (isAdmin) return query.refetch(); },
    updateUserPermissions,
    updateUserRole: (userId: string, role: UserRole) => roleMutation.mutateAsync({ userId, role }),
    savingRole: roleMutation.isPending,
  };
};

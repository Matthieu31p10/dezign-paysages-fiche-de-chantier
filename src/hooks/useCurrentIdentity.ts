import { useQuery } from '@tanstack/react-query';
import { useCloudAuth } from '@/context/CloudAuthContext';
import { supabase } from '@/integrations/supabase/client';
import { getHighestRole } from '@/utils/permissions';

// Shared by settings (outside AuthProvider) and the signed-in user context.
export const useCurrentIdentity = () => {
  const { user, loading } = useCloudAuth();
  const query = useQuery({
    queryKey: ['current-user-profile', user?.id],
    enabled: !!user,
    queryFn: async () => {
      const [profile, roles] = await Promise.all([
        supabase.from('profiles').select('first_name,last_name,permissions').eq('id', user!.id).maybeSingle(),
        supabase.from('user_roles').select('role').eq('user_id', user!.id),
      ]);
      if (profile.error) throw profile.error;
      if (roles.error) throw roles.error;
      return { profile: profile.data, role: getHighestRole((roles.data || []).map(r => r.role)),
        hasAssignedRole: (roles.data || []).length > 0 };
    },
  });
  return { ...query, user, loading: loading || (!!user && query.isPending) };
};
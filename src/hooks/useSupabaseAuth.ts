import { useCloudAuth } from '@/context/CloudAuthContext';

// All consumers share the same Cloud session and listener.
export const useSupabaseAuth = useCloudAuth;

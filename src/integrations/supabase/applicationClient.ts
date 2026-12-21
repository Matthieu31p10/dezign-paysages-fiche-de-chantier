import type { SupabaseClient } from '@supabase/supabase-js';
import { supabase as cloudClient } from './client';
import type { Database } from './legacyDatabase';

// Transitional application contract only: this does not create or migrate tables.
// Reuse the generated client so preview sessions, fetch and auth remain managed.
export const supabase = cloudClient as unknown as SupabaseClient<Database>;
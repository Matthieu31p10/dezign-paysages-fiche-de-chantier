CREATE TYPE public.app_role AS ENUM ('admin','manager','user','readonly');

CREATE TABLE public.active_sessions (
  device_fingerprint text,
  expires_at timestamptz NOT NULL,
  geolocation jsonb DEFAULT '{}'::jsonb,
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  ip_address inet NOT NULL,
  is_suspicious boolean DEFAULT false,
  last_activity timestamptz NOT NULL DEFAULT now(),
  login_time timestamptz NOT NULL DEFAULT now(),
  mfa_verified boolean DEFAULT false,
  session_token_hash text NOT NULL,
  user_agent text,
  user_id uuid NOT NULL
);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.active_sessions TO authenticated;

GRANT ALL ON public.active_sessions TO service_role;

ALTER TABLE public.active_sessions ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.blank_worksheet_consumables (
  blank_worksheet_id uuid,
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  product text NOT NULL,
  quantity numeric NOT NULL,
  saved_for_reuse boolean DEFAULT false,
  supplier text NOT NULL,
  total_price numeric NOT NULL,
  unit text NOT NULL,
  unit_price numeric NOT NULL
);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.blank_worksheet_consumables TO authenticated;

GRANT ALL ON public.blank_worksheet_consumables TO service_role;

ALTER TABLE public.blank_worksheet_consumables ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.blank_worksheets (
  address text,
  arrival text,
  break_time text,
  client_name text,
  client_signature text,
  contact_email text,
  contact_phone text,
  created_at timestamptz DEFAULT now(),
  created_by text,
  date text NOT NULL,
  departure text,
  end_time text,
  hourly_rate numeric,
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  invoiced boolean DEFAULT false,
  is_archived boolean DEFAULT false,
  is_quote_signed boolean DEFAULT false,
  linked_project_id uuid,
  notes text,
  personnel text[] NOT NULL DEFAULT '{}',
  signed_quote_amount numeric,
  tasks text,
  total_hours numeric NOT NULL DEFAULT 0,
  waste_management text,
  water_consumption numeric DEFAULT 0
);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.blank_worksheets TO authenticated;

GRANT ALL ON public.blank_worksheets TO service_role;

ALTER TABLE public.blank_worksheets ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.client_connections (
  assigned_projects text[] DEFAULT '{}',
  client_name text NOT NULL,
  created_at timestamptz DEFAULT now(),
  email text NOT NULL,
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  is_active boolean DEFAULT true,
  last_login timestamptz,
  password text NOT NULL,
  password_hash text,
  visibility_permissions jsonb DEFAULT '{}'::jsonb,
  UNIQUE(email),
  CHECK(password = ''),
  CHECK(password_hash IS NULL)
);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.client_connections TO authenticated;

GRANT ALL ON public.client_connections TO service_role;

ALTER TABLE public.client_connections ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.client_connections ALTER COLUMN password SET DEFAULT '';

COMMENT ON COLUMN public.client_connections.password IS 'DEPRECATED: credentials are managed exclusively by Cloud Auth';

COMMENT ON COLUMN public.client_connections.password_hash IS 'DEPRECATED: credentials are managed exclusively by Cloud Auth';

CREATE TABLE public.consumables (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  product text NOT NULL,
  quantity numeric NOT NULL,
  saved_for_reuse boolean DEFAULT false,
  supplier text NOT NULL,
  total_price numeric NOT NULL,
  unit text NOT NULL,
  unit_price numeric NOT NULL,
  work_log_id uuid
);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.consumables TO authenticated;

GRANT ALL ON public.consumables TO service_role;

ALTER TABLE public.consumables ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.custom_tasks (
  created_at timestamptz DEFAULT now(),
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL
);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.custom_tasks TO authenticated;

GRANT ALL ON public.custom_tasks TO service_role;

ALTER TABLE public.custom_tasks ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.data_access_log (
  created_at timestamptz NOT NULL DEFAULT now(),
  error_message text,
  execution_time_ms numeric,
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  ip_address inet,
  operation text NOT NULL,
  query_hash text,
  record_ids text[] DEFAULT '{}',
  row_count numeric DEFAULT 0,
  success boolean NOT NULL,
  table_name text NOT NULL,
  user_id uuid
);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.data_access_log TO authenticated;

GRANT ALL ON public.data_access_log TO service_role;

ALTER TABLE public.data_access_log ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.login_history (
  created_at timestamptz NOT NULL DEFAULT now(),
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  ip_address text,
  login_time timestamptz NOT NULL DEFAULT now(),
  user_agent text,
  user_email text NOT NULL,
  user_id uuid NOT NULL,
  user_name text NOT NULL
);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.login_history TO authenticated;

GRANT ALL ON public.login_history TO service_role;

ALTER TABLE public.login_history ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.monthly_passage_distributions (
  created_at timestamptz NOT NULL DEFAULT now(),
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  monthly_visits jsonb NOT NULL DEFAULT '{}'::jsonb,
  project_id uuid NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now()
);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.monthly_passage_distributions TO authenticated;

GRANT ALL ON public.monthly_passage_distributions TO service_role;

ALTER TABLE public.monthly_passage_distributions ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.personnel (
  active boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  driving_license text,
  email text,
  emergency_contact_name text,
  emergency_contact_phone text,
  employee_id text,
  hire_date text,
  hourly_rate numeric,
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  notes text,
  phone text,
  position text,
  skills text[] DEFAULT '{}',
  updated_at timestamptz NOT NULL DEFAULT now()
);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.personnel TO authenticated;

GRANT ALL ON public.personnel TO service_role;

ALTER TABLE public.personnel ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.profiles (
  created_at timestamptz DEFAULT now(),
  email text,
  first_name text,
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  last_name text,
  permissions jsonb DEFAULT '{}'::jsonb,
  role text DEFAULT 'readonly',
  updated_at timestamptz DEFAULT now()
);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.profiles TO authenticated;

GRANT ALL ON public.profiles TO service_role;

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.project_day_locks (
  created_at timestamptz NOT NULL DEFAULT now(),
  day_of_week numeric NOT NULL,
  description text,
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  is_active boolean NOT NULL DEFAULT true,
  min_days_between_visits numeric,
  project_id uuid NOT NULL,
  reason text NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now()
);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.project_day_locks TO authenticated;

GRANT ALL ON public.project_day_locks TO service_role;

ALTER TABLE public.project_day_locks ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.project_documents (
  created_at timestamptz DEFAULT now(),
  file_path text NOT NULL,
  file_size numeric,
  file_type text NOT NULL,
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  project_id uuid NOT NULL,
  updated_at timestamptz DEFAULT now()
);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.project_documents TO authenticated;

GRANT ALL ON public.project_documents TO service_role;

ALTER TABLE public.project_documents ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.project_teams (
  created_at timestamptz DEFAULT now(),
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  is_primary boolean DEFAULT false,
  project_id uuid NOT NULL,
  team_id uuid NOT NULL
);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.project_teams TO authenticated;

GRANT ALL ON public.project_teams TO service_role;

ALTER TABLE public.project_teams ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.projects (
  additional_info text,
  address text NOT NULL,
  annual_total_hours numeric DEFAULT 0,
  annual_visits numeric DEFAULT 0,
  client_name text,
  contact_email text,
  contact_name text,
  contact_phone text,
  contract_details text,
  contract_document_url text,
  created_at timestamptz DEFAULT now(),
  end_date text,
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  irrigation text,
  is_archived boolean DEFAULT false,
  mower_type text,
  name text NOT NULL,
  project_type text,
  start_date text,
  visit_duration numeric DEFAULT 0
);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.projects TO authenticated;

GRANT ALL ON public.projects TO service_role;

ALTER TABLE public.projects ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.saved_consumables (
  created_at timestamptz DEFAULT now(),
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  product text NOT NULL,
  quantity numeric NOT NULL,
  saved_for_reuse boolean DEFAULT false,
  supplier text NOT NULL,
  total_price numeric NOT NULL,
  unit text NOT NULL,
  unit_price numeric NOT NULL
);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.saved_consumables TO authenticated;

GRANT ALL ON public.saved_consumables TO service_role;

ALTER TABLE public.saved_consumables ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.security_events (
  created_at timestamptz NOT NULL DEFAULT now(),
  event_details jsonb NOT NULL DEFAULT '{}'::jsonb,
  event_type text NOT NULL,
  geolocation jsonb DEFAULT '{}'::jsonb,
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  ip_address inet,
  resolution_notes text,
  resolved_at timestamptz,
  resource_accessed text,
  risk_score numeric DEFAULT 0,
  session_id text,
  severity text NOT NULL,
  user_agent text,
  user_email text,
  user_id uuid
);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.security_events TO authenticated;

GRANT ALL ON public.security_events TO service_role;

ALTER TABLE public.security_events ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.settings (
  app_configuration jsonb DEFAULT '{}'::jsonb,
  auto_save_enabled boolean DEFAULT true,
  company_address text,
  company_email text,
  company_logo text,
  company_manager_name text,
  company_name text,
  company_phone text,
  created_at timestamptz DEFAULT now(),
  default_break_time text,
  default_work_end_time text,
  default_work_start_time text,
  hourly_rate numeric,
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  login_background_image text,
  notification_preferences jsonb DEFAULT '{}'::jsonb,
  theme_preference text,
  updated_at timestamptz DEFAULT now(),
  user_preferences jsonb DEFAULT '{}'::jsonb,
  vat_rate text
);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.settings TO authenticated;

GRANT ALL ON public.settings TO service_role;

ALTER TABLE public.settings ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.teams (
  color text,
  created_at timestamptz DEFAULT now(),
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL
);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.teams TO authenticated;

GRANT ALL ON public.teams TO service_role;

ALTER TABLE public.teams ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.user_roles (
  assigned_at timestamptz DEFAULT now(),
  assigned_by uuid,
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  role public.app_role NOT NULL,
  user_id uuid NOT NULL,
  UNIQUE(user_id, role)
);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.user_roles TO authenticated;

GRANT ALL ON public.user_roles TO service_role;

ALTER TABLE public.user_roles ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.work_logs (
  address text,
  arrival text,
  attached_documents jsonb DEFAULT '[]'::jsonb,
  break_time text,
  client_name text,
  client_signature text,
  contact_email text,
  contact_phone text,
  created_at timestamptz DEFAULT now(),
  created_by text,
  date text NOT NULL,
  departure text,
  end_time text,
  hourly_rate numeric,
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  invoiced boolean DEFAULT false,
  is_archived boolean DEFAULT false,
  is_quote_signed boolean DEFAULT false,
  linked_project_id uuid,
  notes text,
  personnel text[] NOT NULL,
  project_id uuid NOT NULL,
  signed_quote_amount numeric,
  tasks text,
  total_hours numeric NOT NULL DEFAULT 0,
  waste_management text,
  water_consumption numeric DEFAULT 0
);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.work_logs TO authenticated;

GRANT ALL ON public.work_logs TO service_role;

ALTER TABLE public.work_logs ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.project_teams ADD CONSTRAINT project_teams_project_id_fkey FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;

CREATE INDEX project_teams_project_id_idx ON public.project_teams(project_id);

ALTER TABLE public.project_teams ADD CONSTRAINT project_teams_team_id_fkey FOREIGN KEY (team_id) REFERENCES public.teams(id) ON DELETE CASCADE;

CREATE INDEX project_teams_team_id_idx ON public.project_teams(team_id);

ALTER TABLE public.project_documents ADD CONSTRAINT project_documents_project_id_fkey FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;

CREATE INDEX project_documents_project_id_idx ON public.project_documents(project_id);

ALTER TABLE public.project_day_locks ADD CONSTRAINT project_day_locks_project_id_fkey FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;

CREATE INDEX project_day_locks_project_id_idx ON public.project_day_locks(project_id);

ALTER TABLE public.monthly_passage_distributions ADD CONSTRAINT monthly_passage_distributions_project_id_fkey FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;

CREATE INDEX monthly_passage_distributions_project_id_idx ON public.monthly_passage_distributions(project_id);

ALTER TABLE public.work_logs ADD CONSTRAINT work_logs_project_id_fkey FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;

CREATE INDEX work_logs_project_id_idx ON public.work_logs(project_id);

ALTER TABLE public.work_logs ADD CONSTRAINT work_logs_linked_project_id_fkey FOREIGN KEY (linked_project_id) REFERENCES public.projects(id) ON DELETE SET NULL;

CREATE INDEX work_logs_linked_project_id_idx ON public.work_logs(linked_project_id);

ALTER TABLE public.blank_worksheets ADD CONSTRAINT blank_worksheets_linked_project_id_fkey FOREIGN KEY (linked_project_id) REFERENCES public.projects(id) ON DELETE SET NULL;

CREATE INDEX blank_worksheets_linked_project_id_idx ON public.blank_worksheets(linked_project_id);

ALTER TABLE public.consumables ADD CONSTRAINT consumables_work_log_id_fkey FOREIGN KEY (work_log_id) REFERENCES public.work_logs(id) ON DELETE CASCADE;

CREATE INDEX consumables_work_log_id_idx ON public.consumables(work_log_id);

ALTER TABLE public.blank_worksheet_consumables ADD CONSTRAINT blank_worksheet_consumables_blank_worksheet_id_fkey FOREIGN KEY (blank_worksheet_id) REFERENCES public.blank_worksheets(id) ON DELETE CASCADE;

CREATE INDEX blank_worksheet_consumables_blank_worksheet_id_idx ON public.blank_worksheet_consumables(blank_worksheet_id);

CREATE INDEX user_roles_user_id_idx ON public.user_roles(user_id);

CREATE INDEX active_sessions_user_id_idx ON public.active_sessions(user_id);

CREATE INDEX login_history_user_id_idx ON public.login_history(user_id);

CREATE INDEX security_events_user_id_idx ON public.security_events(user_id);

CREATE INDEX data_access_log_user_id_idx ON public.data_access_log(user_id);

ALTER TABLE public.user_roles ADD CONSTRAINT user_roles_user_id_fkey FOREIGN KEY(user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

CREATE FUNCTION public.has_role(_user_id uuid, _role public.app_role) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=public AS $$
 SELECT EXISTS(SELECT 1 FROM public.user_roles WHERE user_id=_user_id AND role=_role);
$$;
CREATE FUNCTION public.get_user_role_secure(_user_id uuid) RETURNS text
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=public AS $$
 SELECT coalesce((SELECT role::text FROM public.user_roles WHERE user_id=_user_id ORDER BY CASE role WHEN 'admin' THEN 4 WHEN 'manager' THEN 3 WHEN 'user' THEN 2 ELSE 1 END DESC LIMIT 1),'readonly');
$$;
CREATE FUNCTION public.has_permission_level(user_id uuid, required_level text) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=public AS $$
 SELECT EXISTS(SELECT 1 FROM public.user_roles r WHERE r.user_id=has_permission_level.user_id AND
 CASE r.role WHEN 'admin' THEN 4 WHEN 'manager' THEN 3 WHEN 'user' THEN 2 ELSE 1 END >=
 CASE required_level WHEN 'admin' THEN 4 WHEN 'manager' THEN 3 WHEN 'user' THEN 2 WHEN 'readonly' THEN 1 ELSE 99 END);
$$;
CREATE FUNCTION public.get_user_role(user_id uuid) RETURNS text LANGUAGE sql STABLE SET search_path=public AS $$ SELECT public.get_user_role_secure(user_id); $$;
CREATE FUNCTION public.is_admin_secure(_user_id uuid) RETURNS boolean LANGUAGE sql STABLE SET search_path=public AS $$ SELECT public.has_role(_user_id,'admin'); $$;
CREATE FUNCTION public.is_manager_or_admin_secure(_user_id uuid) RETURNS boolean LANGUAGE sql STABLE SET search_path=public AS $$ SELECT public.has_permission_level(_user_id,'manager'); $$;
CREATE FUNCTION public.is_admin(user_id uuid) RETURNS boolean LANGUAGE sql STABLE SET search_path=public AS $$ SELECT public.is_admin_secure(user_id); $$;
CREATE FUNCTION public.is_manager_or_admin(user_id uuid) RETURNS boolean LANGUAGE sql STABLE SET search_path=public AS $$ SELECT public.is_manager_or_admin_secure(user_id); $$;

CREATE FUNCTION public.set_user_role(_user_id uuid, _role public.app_role) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=public AS $$
BEGIN
 IF NOT public.has_role(auth.uid(),'admin') THEN RAISE EXCEPTION 'Accès administrateur requis'; END IF;
 IF _user_id=auth.uid() AND _role<>'admin' THEN RAISE EXCEPTION 'Vous ne pouvez pas retirer votre propre accès administrateur'; END IF;
 DELETE FROM public.user_roles WHERE user_id=_user_id;
 INSERT INTO public.user_roles(user_id,role,assigned_by) VALUES(_user_id,_role,auth.uid());
END;
$$;

CREATE FUNCTION public.create_signup_profile() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path=public AS $$
BEGIN
 INSERT INTO public.profiles(id,email,first_name,last_name) VALUES(new.id,new.email,coalesce(new.raw_user_meta_data->>'first_name',''),coalesce(new.raw_user_meta_data->>'last_name',''));
 RETURN new;
END;
$$;
CREATE TRIGGER create_signup_profile AFTER INSERT ON auth.users FOR EACH ROW EXECUTE FUNCTION public.create_signup_profile();
COMMENT ON COLUMN public.profiles.role IS 'DEPRECATED: authoritative roles live in public.user_roles';
COMMENT ON COLUMN public.profiles.permissions IS 'DEPRECATED: authorization is enforced through protected roles';

CREATE POLICY profiles_read ON public.profiles FOR SELECT TO authenticated USING(id=(select auth.uid()) OR (select public.is_manager_or_admin_secure(auth.uid())));
CREATE POLICY profiles_update ON public.profiles FOR UPDATE TO authenticated USING((select public.is_admin_secure(auth.uid()))) WITH CHECK((select public.is_admin_secure(auth.uid())));
CREATE POLICY roles_read ON public.user_roles FOR SELECT TO authenticated USING(user_id=(select auth.uid()) OR (select public.is_manager_or_admin_secure(auth.uid())));
REVOKE INSERT,UPDATE,DELETE ON public.user_roles FROM authenticated;
REVOKE INSERT,DELETE ON public.profiles FROM authenticated;

CREATE FUNCTION public.get_client_dashboard() RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=public AS $$
DECLARE c public.client_connections; result jsonb;
BEGIN
 IF auth.uid() IS NULL THEN RAISE EXCEPTION 'Connexion requise'; END IF;
 SELECT * INTO c FROM public.client_connections WHERE lower(email)=lower(auth.jwt()->>'email') AND is_active=true;
 IF c.id IS NULL THEN RETURN NULL; END IF;
 SELECT jsonb_build_object('client',jsonb_build_object('id',c.id,'clientName',c.client_name,'email',c.email,'assignedProjects',c.assigned_projects,'isActive',c.is_active,'visibilityPermissions',c.visibility_permissions,'createdAt',c.created_at),
 'projects',coalesce((SELECT jsonb_agg(jsonb_build_object(
 'id',p.id,'name',CASE WHEN c.visibility_permissions->>'showProjectName'='true' THEN p.name END,
 'address',CASE WHEN c.visibility_permissions->>'showAddress'='true' THEN p.address END,
 'projectType',CASE WHEN c.visibility_permissions->>'showProjectType'='true' THEN p.project_type END,
 'clientName',CASE WHEN c.visibility_permissions->>'showClientName'='true' THEN p.client_name END,
 'contact',CASE WHEN c.visibility_permissions->>'showContactInfo'='true' THEN jsonb_build_object('phone',p.contact_phone,'email',p.contact_email,'name',p.contact_name) ELSE '{}'::jsonb END,
 'contract',CASE WHEN c.visibility_permissions->>'showContractDetails'='true' THEN jsonb_build_object('details',p.contract_details) ELSE '{}'::jsonb END,
 'annualVisits',CASE WHEN c.visibility_permissions->>'showAnnualVisits'='true' THEN p.annual_visits END,
 'visitDuration',CASE WHEN c.visibility_permissions->>'showVisitDuration'='true' THEN p.visit_duration END,
 'startDate',CASE WHEN c.visibility_permissions->>'showStartEndDates'='true' THEN p.start_date END,
 'endDate',CASE WHEN c.visibility_permissions->>'showStartEndDates'='true' THEN p.end_date END,
 'irrigation',CASE WHEN c.visibility_permissions->>'showIrrigation'='true' THEN p.irrigation END,
 'mowerType',CASE WHEN c.visibility_permissions->>'showMowerType'='true' THEN p.mower_type END,
 'additionalInfo',CASE WHEN c.visibility_permissions->>'showAdditionalInfo'='true' THEN p.additional_info END
 )) FROM public.projects p WHERE p.id::text=ANY(c.assigned_projects) AND NOT coalesce(p.is_archived,false)), '[]'::jsonb),
 'workLogs',coalesce((SELECT jsonb_agg(jsonb_build_object('id',w.id,'projectId',w.project_id,'date',w.date,
 'personnel',CASE WHEN c.visibility_permissions->>'showPersonnel'='true' THEN to_jsonb(w.personnel) ELSE '[]'::jsonb END,
 'timeTracking',CASE WHEN c.visibility_permissions->>'showTimeTracking'='true' THEN jsonb_build_object('totalHours',w.total_hours) ELSE '{}'::jsonb END,
 'tasks',CASE WHEN c.visibility_permissions->>'showTasks'='true' THEN w.tasks END,
 'notes',CASE WHEN c.visibility_permissions->>'showNotes'='true' THEN w.notes END,
 'invoiced',CASE WHEN c.visibility_permissions->>'showInvoicedStatus'='true' THEN w.invoiced END
 )) FROM public.work_logs w JOIN public.projects p ON p.id=w.project_id WHERE w.project_id::text=ANY(c.assigned_projects) AND c.visibility_permissions->>'showWorkLogs'='true' AND NOT coalesce(w.is_archived,false) AND NOT coalesce(p.is_archived,false)), '[]'::jsonb)) INTO result;
 RETURN result;
END;
$$;

CREATE POLICY teams_read ON public.teams FOR SELECT TO authenticated USING((select public.has_permission_level(auth.uid(),'readonly')));
CREATE POLICY teams_insert ON public.teams FOR INSERT TO authenticated WITH CHECK((select public.has_permission_level(auth.uid(),'manager')));
CREATE POLICY teams_update ON public.teams FOR UPDATE TO authenticated USING((select public.has_permission_level(auth.uid(),'manager'))) WITH CHECK((select public.has_permission_level(auth.uid(),'manager')));
CREATE POLICY teams_delete ON public.teams FOR DELETE TO authenticated USING((select public.has_permission_level(auth.uid(),'manager')));

CREATE POLICY projects_read ON public.projects FOR SELECT TO authenticated USING((select public.has_permission_level(auth.uid(),'readonly')));
CREATE POLICY projects_insert ON public.projects FOR INSERT TO authenticated WITH CHECK((select public.has_permission_level(auth.uid(),'user')));
CREATE POLICY projects_update ON public.projects FOR UPDATE TO authenticated USING((select public.has_permission_level(auth.uid(),'user'))) WITH CHECK((select public.has_permission_level(auth.uid(),'user')));
CREATE POLICY projects_delete ON public.projects FOR DELETE TO authenticated USING((select public.has_permission_level(auth.uid(),'manager')));

CREATE POLICY project_teams_read ON public.project_teams FOR SELECT TO authenticated USING((select public.has_permission_level(auth.uid(),'readonly')));
CREATE POLICY project_teams_insert ON public.project_teams FOR INSERT TO authenticated WITH CHECK((select public.has_permission_level(auth.uid(),'user')));
CREATE POLICY project_teams_update ON public.project_teams FOR UPDATE TO authenticated USING((select public.has_permission_level(auth.uid(),'user'))) WITH CHECK((select public.has_permission_level(auth.uid(),'user')));
CREATE POLICY project_teams_delete ON public.project_teams FOR DELETE TO authenticated USING((select public.has_permission_level(auth.uid(),'manager')));

CREATE POLICY project_documents_read ON public.project_documents FOR SELECT TO authenticated USING((select public.has_permission_level(auth.uid(),'readonly')));
CREATE POLICY project_documents_insert ON public.project_documents FOR INSERT TO authenticated WITH CHECK((select public.has_permission_level(auth.uid(),'user')));
CREATE POLICY project_documents_update ON public.project_documents FOR UPDATE TO authenticated USING((select public.has_permission_level(auth.uid(),'user'))) WITH CHECK((select public.has_permission_level(auth.uid(),'user')));
CREATE POLICY project_documents_delete ON public.project_documents FOR DELETE TO authenticated USING((select public.has_permission_level(auth.uid(),'manager')));

CREATE POLICY project_day_locks_read ON public.project_day_locks FOR SELECT TO authenticated USING((select public.has_permission_level(auth.uid(),'readonly')));
CREATE POLICY project_day_locks_insert ON public.project_day_locks FOR INSERT TO authenticated WITH CHECK((select public.has_permission_level(auth.uid(),'user')));
CREATE POLICY project_day_locks_update ON public.project_day_locks FOR UPDATE TO authenticated USING((select public.has_permission_level(auth.uid(),'user'))) WITH CHECK((select public.has_permission_level(auth.uid(),'user')));
CREATE POLICY project_day_locks_delete ON public.project_day_locks FOR DELETE TO authenticated USING((select public.has_permission_level(auth.uid(),'manager')));

CREATE POLICY monthly_passage_distributions_read ON public.monthly_passage_distributions FOR SELECT TO authenticated USING((select public.has_permission_level(auth.uid(),'readonly')));
CREATE POLICY monthly_passage_distributions_insert ON public.monthly_passage_distributions FOR INSERT TO authenticated WITH CHECK((select public.has_permission_level(auth.uid(),'user')));
CREATE POLICY monthly_passage_distributions_update ON public.monthly_passage_distributions FOR UPDATE TO authenticated USING((select public.has_permission_level(auth.uid(),'user'))) WITH CHECK((select public.has_permission_level(auth.uid(),'user')));
CREATE POLICY monthly_passage_distributions_delete ON public.monthly_passage_distributions FOR DELETE TO authenticated USING((select public.has_permission_level(auth.uid(),'manager')));

CREATE POLICY work_logs_read ON public.work_logs FOR SELECT TO authenticated USING((select public.has_permission_level(auth.uid(),'readonly')));
CREATE POLICY work_logs_insert ON public.work_logs FOR INSERT TO authenticated WITH CHECK((select public.has_permission_level(auth.uid(),'user')));
CREATE POLICY work_logs_update ON public.work_logs FOR UPDATE TO authenticated USING((select public.has_permission_level(auth.uid(),'user'))) WITH CHECK((select public.has_permission_level(auth.uid(),'user')));
CREATE POLICY work_logs_delete ON public.work_logs FOR DELETE TO authenticated USING((select public.has_permission_level(auth.uid(),'manager')));

CREATE POLICY blank_worksheets_read ON public.blank_worksheets FOR SELECT TO authenticated USING((select public.has_permission_level(auth.uid(),'readonly')));
CREATE POLICY blank_worksheets_insert ON public.blank_worksheets FOR INSERT TO authenticated WITH CHECK((select public.has_permission_level(auth.uid(),'user')));
CREATE POLICY blank_worksheets_update ON public.blank_worksheets FOR UPDATE TO authenticated USING((select public.has_permission_level(auth.uid(),'user'))) WITH CHECK((select public.has_permission_level(auth.uid(),'user')));
CREATE POLICY blank_worksheets_delete ON public.blank_worksheets FOR DELETE TO authenticated USING((select public.has_permission_level(auth.uid(),'manager')));

CREATE POLICY consumables_read ON public.consumables FOR SELECT TO authenticated USING((select public.has_permission_level(auth.uid(),'readonly')));
CREATE POLICY consumables_insert ON public.consumables FOR INSERT TO authenticated WITH CHECK((select public.has_permission_level(auth.uid(),'user')));
CREATE POLICY consumables_update ON public.consumables FOR UPDATE TO authenticated USING((select public.has_permission_level(auth.uid(),'user'))) WITH CHECK((select public.has_permission_level(auth.uid(),'user')));
CREATE POLICY consumables_delete ON public.consumables FOR DELETE TO authenticated USING((select public.has_permission_level(auth.uid(),'manager')));

CREATE POLICY blank_worksheet_consumables_read ON public.blank_worksheet_consumables FOR SELECT TO authenticated USING((select public.has_permission_level(auth.uid(),'readonly')));
CREATE POLICY blank_worksheet_consumables_insert ON public.blank_worksheet_consumables FOR INSERT TO authenticated WITH CHECK((select public.has_permission_level(auth.uid(),'user')));
CREATE POLICY blank_worksheet_consumables_update ON public.blank_worksheet_consumables FOR UPDATE TO authenticated USING((select public.has_permission_level(auth.uid(),'user'))) WITH CHECK((select public.has_permission_level(auth.uid(),'user')));
CREATE POLICY blank_worksheet_consumables_delete ON public.blank_worksheet_consumables FOR DELETE TO authenticated USING((select public.has_permission_level(auth.uid(),'manager')));

CREATE POLICY saved_consumables_read ON public.saved_consumables FOR SELECT TO authenticated USING((select public.has_permission_level(auth.uid(),'readonly')));
CREATE POLICY saved_consumables_insert ON public.saved_consumables FOR INSERT TO authenticated WITH CHECK((select public.has_permission_level(auth.uid(),'user')));
CREATE POLICY saved_consumables_update ON public.saved_consumables FOR UPDATE TO authenticated USING((select public.has_permission_level(auth.uid(),'user'))) WITH CHECK((select public.has_permission_level(auth.uid(),'user')));
CREATE POLICY saved_consumables_delete ON public.saved_consumables FOR DELETE TO authenticated USING((select public.has_permission_level(auth.uid(),'manager')));

CREATE POLICY custom_tasks_read ON public.custom_tasks FOR SELECT TO authenticated USING((select public.has_permission_level(auth.uid(),'readonly')));
CREATE POLICY custom_tasks_insert ON public.custom_tasks FOR INSERT TO authenticated WITH CHECK((select public.has_permission_level(auth.uid(),'user')));
CREATE POLICY custom_tasks_update ON public.custom_tasks FOR UPDATE TO authenticated USING((select public.has_permission_level(auth.uid(),'user'))) WITH CHECK((select public.has_permission_level(auth.uid(),'user')));
CREATE POLICY custom_tasks_delete ON public.custom_tasks FOR DELETE TO authenticated USING((select public.has_permission_level(auth.uid(),'manager')));

CREATE POLICY personnel_read ON public.personnel FOR SELECT TO authenticated USING((select public.has_permission_level(auth.uid(),'manager')));
CREATE POLICY personnel_insert ON public.personnel FOR INSERT TO authenticated WITH CHECK((select public.has_permission_level(auth.uid(),'manager')));
CREATE POLICY personnel_update ON public.personnel FOR UPDATE TO authenticated USING((select public.has_permission_level(auth.uid(),'manager'))) WITH CHECK((select public.has_permission_level(auth.uid(),'manager')));
CREATE POLICY personnel_delete ON public.personnel FOR DELETE TO authenticated USING((select public.has_permission_level(auth.uid(),'manager')));

CREATE POLICY settings_read ON public.settings FOR SELECT TO authenticated USING((select public.has_permission_level(auth.uid(),'readonly')));
CREATE POLICY settings_insert ON public.settings FOR INSERT TO authenticated WITH CHECK((select public.has_permission_level(auth.uid(),'admin')));
CREATE POLICY settings_update ON public.settings FOR UPDATE TO authenticated USING((select public.has_permission_level(auth.uid(),'admin'))) WITH CHECK((select public.has_permission_level(auth.uid(),'admin')));
CREATE POLICY settings_delete ON public.settings FOR DELETE TO authenticated USING((select public.has_permission_level(auth.uid(),'admin')));

CREATE POLICY client_connections_read ON public.client_connections FOR SELECT TO authenticated USING((select public.has_permission_level(auth.uid(),'manager')));
CREATE POLICY client_connections_insert ON public.client_connections FOR INSERT TO authenticated WITH CHECK((select public.has_permission_level(auth.uid(),'admin')));
CREATE POLICY client_connections_update ON public.client_connections FOR UPDATE TO authenticated USING((select public.has_permission_level(auth.uid(),'admin'))) WITH CHECK((select public.has_permission_level(auth.uid(),'admin')));
CREATE POLICY client_connections_delete ON public.client_connections FOR DELETE TO authenticated USING((select public.has_permission_level(auth.uid(),'admin')));

CREATE POLICY active_sessions_read ON public.active_sessions FOR SELECT TO authenticated USING(user_id=(select auth.uid()) OR (select public.is_admin_secure(auth.uid())));
CREATE POLICY active_sessions_insert ON public.active_sessions FOR INSERT TO authenticated WITH CHECK(user_id=(select auth.uid()));
CREATE POLICY active_sessions_update ON public.active_sessions FOR UPDATE TO authenticated USING((select public.is_admin_secure(auth.uid()))) WITH CHECK((select public.is_admin_secure(auth.uid())));

CREATE POLICY login_history_read ON public.login_history FOR SELECT TO authenticated USING(user_id=(select auth.uid()) OR (select public.is_admin_secure(auth.uid())));
CREATE POLICY login_history_insert ON public.login_history FOR INSERT TO authenticated WITH CHECK(user_id=(select auth.uid()));
CREATE POLICY login_history_update ON public.login_history FOR UPDATE TO authenticated USING((select public.is_admin_secure(auth.uid()))) WITH CHECK((select public.is_admin_secure(auth.uid())));

CREATE POLICY security_events_read ON public.security_events FOR SELECT TO authenticated USING(user_id=(select auth.uid()) OR (select public.is_admin_secure(auth.uid())));
CREATE POLICY security_events_insert ON public.security_events FOR INSERT TO authenticated WITH CHECK(user_id=(select auth.uid()));
CREATE POLICY security_events_update ON public.security_events FOR UPDATE TO authenticated USING((select public.is_admin_secure(auth.uid()))) WITH CHECK((select public.is_admin_secure(auth.uid())));

CREATE POLICY data_access_log_read ON public.data_access_log FOR SELECT TO authenticated USING(user_id=(select auth.uid()) OR (select public.is_admin_secure(auth.uid())));
CREATE POLICY data_access_log_insert ON public.data_access_log FOR INSERT TO authenticated WITH CHECK(user_id=(select auth.uid()));
CREATE POLICY data_access_log_update ON public.data_access_log FOR UPDATE TO authenticated USING((select public.is_admin_secure(auth.uid()))) WITH CHECK((select public.is_admin_secure(auth.uid())));

REVOKE ALL ON FUNCTION public.has_role(uuid,public.app_role) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.has_role(uuid,public.app_role) TO authenticated,service_role;

REVOKE ALL ON FUNCTION public.get_user_role_secure(uuid) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.get_user_role_secure(uuid) TO authenticated,service_role;

REVOKE ALL ON FUNCTION public.has_permission_level(uuid,text) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.has_permission_level(uuid,text) TO authenticated,service_role;

REVOKE ALL ON FUNCTION public.get_user_role(uuid) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.get_user_role(uuid) TO authenticated,service_role;

REVOKE ALL ON FUNCTION public.is_admin_secure(uuid) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.is_admin_secure(uuid) TO authenticated,service_role;

REVOKE ALL ON FUNCTION public.is_manager_or_admin_secure(uuid) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.is_manager_or_admin_secure(uuid) TO authenticated,service_role;

REVOKE ALL ON FUNCTION public.is_admin(uuid) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.is_admin(uuid) TO authenticated,service_role;

REVOKE ALL ON FUNCTION public.is_manager_or_admin(uuid) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.is_manager_or_admin(uuid) TO authenticated,service_role;

REVOKE ALL ON FUNCTION public.set_user_role(uuid,public.app_role) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.set_user_role(uuid,public.app_role) TO authenticated,service_role;

REVOKE ALL ON FUNCTION public.get_client_dashboard() FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.get_client_dashboard() TO authenticated,service_role;

REVOKE ALL ON FUNCTION public.create_signup_profile() FROM PUBLIC,anon,authenticated;

INSERT INTO public.settings(id,company_name,company_logo,login_background_image,default_work_start_time,default_work_end_time,default_break_time,theme_preference) VALUES('00000000-0000-0000-0000-000000000001','','','','08:00','17:00','30','system');

CREATE POLICY documents_read ON storage.objects FOR SELECT TO authenticated USING(bucket_id IN ('project-documents','worklog-documents') AND (select public.has_permission_level(auth.uid(),'readonly')));
CREATE POLICY documents_insert ON storage.objects FOR INSERT TO authenticated WITH CHECK(bucket_id IN ('project-documents','worklog-documents') AND (select public.has_permission_level(auth.uid(),'user')));
CREATE POLICY documents_delete ON storage.objects FOR DELETE TO authenticated USING(bucket_id IN ('project-documents','worklog-documents') AND (select public.has_permission_level(auth.uid(),'manager')));

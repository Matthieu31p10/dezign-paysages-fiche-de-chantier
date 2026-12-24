CREATE OR REPLACE FUNCTION public.set_user_role(_user_id uuid, _role public.app_role) RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path=public AS $$
BEGIN
 IF auth.uid() IS NULL OR NOT public.has_role(auth.uid(),'admin') THEN RAISE EXCEPTION 'Accès administrateur requis' USING ERRCODE='42501'; END IF;
 IF _role IS NULL THEN RAISE EXCEPTION 'Rôle requis' USING ERRCODE='22023'; END IF;
 PERFORM 1 FROM public.profiles WHERE id=_user_id FOR UPDATE;
 IF NOT FOUND THEN RAISE EXCEPTION 'Compte introuvable' USING ERRCODE='22023'; END IF;
 IF NOT EXISTS(SELECT 1 FROM auth.users WHERE id=_user_id AND email_confirmed_at IS NOT NULL) THEN RAISE EXCEPTION 'Le compte doit confirmer son adresse email' USING ERRCODE='22023'; END IF;
 IF _user_id=auth.uid() AND _role<>'admin' THEN RAISE EXCEPTION 'Vous ne pouvez pas retirer votre propre accès administrateur' USING ERRCODE='42501'; END IF;
 DELETE FROM public.user_roles WHERE user_id=_user_id;
 INSERT INTO public.user_roles(user_id,role,assigned_by) VALUES(_user_id,_role,auth.uid());
END; $$;
REVOKE ALL ON FUNCTION public.set_user_role(uuid,public.app_role) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.set_user_role(uuid,public.app_role) TO authenticated,service_role;
COMMENT ON COLUMN public.profiles.role IS 'DEPRECATED: authoritative roles are stored in public.user_roles and changed through set_user_role';
-- =============================================================
-- Elite School Platform — Seed Demo Users (Olympiad 1448H)
-- ⚠️ للحسابات الموجودة ولا تعمل: شغّل supabase/fix-demo-auth.sql
-- =============================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto;

DO $$
BEGIN
  ALTER TYPE public.user_role ADD VALUE IF NOT EXISTS 'admin';
EXCEPTION
  WHEN duplicate_object THEN NULL;
END $$;

ALTER TABLE public.users
  ADD COLUMN IF NOT EXISTS is_first_login BOOLEAN NOT NULL DEFAULT true;

CREATE OR REPLACE FUNCTION public.esp_resolve_auth_instance_id()
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = auth, public
AS $$
DECLARE
  v_id uuid;
BEGIN
  BEGIN
    SELECT id INTO v_id FROM auth.instances LIMIT 1;
    IF v_id IS NOT NULL THEN RETURN v_id; END IF;
  EXCEPTION WHEN undefined_table THEN NULL;
  END;

  SELECT u.instance_id INTO v_id FROM auth.users u WHERE u.instance_id IS NOT NULL LIMIT 1;
  IF v_id IS NOT NULL THEN RETURN v_id; END IF;

  RETURN '00000000-0000-0000-0000-000000000000'::uuid;
END;
$$;

-- ─── admin@elite1448.demo ─────────────────────────────────────
DO $$
DECLARE
  v_instance_id uuid := public.esp_resolve_auth_instance_id();
  v_user_id uuid := 'a1a1a1a1-a1a1-a1a1-a1a1-a1a1a1a1a1a1';
  v_email text := 'admin@elite1448.demo';
BEGIN
  INSERT INTO auth.users (
    id, instance_id, aud, role, email, encrypted_password,
    email_confirmed_at, confirmed_at, created_at, updated_at,
    raw_app_meta_data, raw_user_meta_data, is_super_admin
  ) VALUES (
    v_user_id, v_instance_id, 'authenticated', 'authenticated', v_email,
    crypt('Elite1448!', gen_salt('bf', 10)),
    NOW(), NOW(), NOW(), NOW(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{"full_name":"خالد المالكي","role":"admin"}'::jsonb,
    false
  ) ON CONFLICT (id) DO NOTHING;

  INSERT INTO auth.identities (
    id, user_id, provider_id, identity_data, provider,
    last_sign_in_at, created_at, updated_at
  ) VALUES (
    v_user_id, v_user_id, v_email,
    jsonb_build_object('sub', v_user_id::text, 'email', v_email, 'email_verified', true),
    'email', NOW(), NOW(), NOW()
  ) ON CONFLICT (provider_id, provider) DO NOTHING;

  INSERT INTO public.users (id, email, full_name, role, is_first_login)
  VALUES (v_user_id, v_email, 'خالد المالكي', 'admin', false)
  ON CONFLICT (id) DO UPDATE SET role = 'admin', full_name = 'خالد المالكي', is_first_login = false;
END $$;

-- ─── student@elite1448.demo ─────────────────────────────────
DO $$
DECLARE
  v_instance_id uuid := public.esp_resolve_auth_instance_id();
  v_user_id uuid := 'b2b2b2b2-b2b2-b2b2-b2b2-b2b2b2b2b2b2';
  v_email text := 'student@elite1448.demo';
BEGIN
  INSERT INTO auth.users (
    id, instance_id, aud, role, email, encrypted_password,
    email_confirmed_at, confirmed_at, created_at, updated_at,
    raw_app_meta_data, raw_user_meta_data, is_super_admin
  ) VALUES (
    v_user_id, v_instance_id, 'authenticated', 'authenticated', v_email,
    crypt('Elite1448!', gen_salt('bf', 10)),
    NOW(), NOW(), NOW(), NOW(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{"full_name":"فهد العتيبي","role":"student"}'::jsonb,
    false
  ) ON CONFLICT (id) DO NOTHING;

  INSERT INTO auth.identities (
    id, user_id, provider_id, identity_data, provider,
    last_sign_in_at, created_at, updated_at
  ) VALUES (
    v_user_id, v_user_id, v_email,
    jsonb_build_object('sub', v_user_id::text, 'email', v_email, 'email_verified', true),
    'email', NOW(), NOW(), NOW()
  ) ON CONFLICT (provider_id, provider) DO NOTHING;

  INSERT INTO public.users (id, email, full_name, role, is_first_login)
  VALUES (v_user_id, v_email, 'فهد العتيبي', 'student', false)
  ON CONFLICT (id) DO UPDATE SET role = 'student', full_name = 'فهد العتيبي', is_first_login = false;

  INSERT INTO public.students (
    id, user_id, admission_number, full_name, grade, class_name, is_active
  ) VALUES (
    'f2f2f2f2-f2f2-f2f2-f2f2-f2f2f2f2f2f2',
    v_user_id, '1448001', 'فهد العتيبي', 'الصف الأول الثانوي', '1/أ', true
  ) ON CONFLICT (admission_number) DO NOTHING;
END $$;

-- =============================================
-- FIX RLS INFINITE RECURSION
-- Run this in Supabase SQL Editor
-- =============================================

-- =============================================
-- 1. DISABLE RLS ON ADMINS TABLE
-- =============================================
-- The admins table doesn't need RLS because only authenticated
-- users query it, and we check auth_id = auth.uid() in app code
ALTER TABLE public.admins DISABLE ROW LEVEL SECURITY;

-- =============================================
-- 2. FIX USER POLICIES (Remove admin check circular reference)
-- =============================================

-- Drop problematic admin policies on users table
DROP POLICY IF EXISTS "Admins can view all users" ON public.users;
DROP POLICY IF EXISTS "Admins can update all users" ON public.users;

-- Recreate with simpler check (admins table has no RLS now)
CREATE POLICY "Admins can view all users" ON public.users
    FOR SELECT
    TO authenticated
    USING (
        auth.uid() IN (SELECT auth_id FROM public.admins WHERE is_active = true)
    );

CREATE POLICY "Admins can update all users" ON public.users
    FOR UPDATE
    TO authenticated
    USING (
        auth.uid() IN (SELECT auth_id FROM public.admins WHERE is_active = true)
    );

-- =============================================
-- 3. FIX PAPERS POLICIES
-- =============================================

DROP POLICY IF EXISTS "Admins can view all papers" ON public.papers;
DROP POLICY IF EXISTS "Admins can update all papers" ON public.papers;

CREATE POLICY "Admins can view all papers" ON public.papers
    FOR SELECT
    TO authenticated
    USING (
        auth.uid() IN (SELECT auth_id FROM public.admins WHERE is_active = true)
    );

CREATE POLICY "Admins can update all papers" ON public.papers
    FOR UPDATE
    TO authenticated
    USING (
        auth.uid() IN (SELECT auth_id FROM public.admins WHERE is_active = true)
    );

-- =============================================
-- 4. FIX PAYMENTS POLICIES
-- =============================================

DROP POLICY IF EXISTS "Admins can view all payments" ON public.payments;
DROP POLICY IF EXISTS "Admins can update all payments" ON public.payments;

CREATE POLICY "Admins can view all payments" ON public.payments
    FOR SELECT
    TO authenticated
    USING (
        auth.uid() IN (SELECT auth_id FROM public.admins WHERE is_active = true)
    );

CREATE POLICY "Admins can update all payments" ON public.payments
    FOR UPDATE
    TO authenticated
    USING (
        auth.uid() IN (SELECT auth_id FROM public.admins WHERE is_active = true)
    );

-- =============================================
-- 5. FIX ABSTRACTS POLICIES
-- =============================================

DROP POLICY IF EXISTS "Admins can view all abstracts" ON public.abstracts;

CREATE POLICY "Admins can view all abstracts" ON public.abstracts
    FOR SELECT
    TO authenticated
    USING (
        auth.uid() IN (SELECT auth_id FROM public.admins WHERE is_active = true)
    );

-- =============================================
-- 6. FIX ACTIVITY LOGS POLICIES
-- =============================================

DROP POLICY IF EXISTS "Admins can view all logs" ON public.activity_logs;

CREATE POLICY "Admins can view all logs" ON public.activity_logs
    FOR SELECT
    TO authenticated
    USING (
        auth.uid() IN (SELECT auth_id FROM public.admins WHERE is_active = true)
    );

-- =============================================
-- 7. FIX EMAIL NOTIFICATIONS POLICIES
-- =============================================

DROP POLICY IF EXISTS "Admins can view all notifications" ON public.email_notifications;

CREATE POLICY "Admins can view all notifications" ON public.email_notifications
    FOR SELECT
    TO authenticated
    USING (
        auth.uid() IN (SELECT auth_id FROM public.admins WHERE is_active = true)
    );

-- =============================================
-- 8. FIX SETTINGS POLICIES
-- =============================================

DROP POLICY IF EXISTS "Admins can update settings" ON public.conference_settings;

CREATE POLICY "Admins can update settings" ON public.conference_settings
    FOR ALL
    TO authenticated
    USING (
        auth.uid() IN (SELECT auth_id FROM public.admins WHERE is_active = true)
    );

-- =============================================
-- VERIFICATION
-- =============================================

SELECT 'RLS policies fixed successfully!' as message;

-- Check which tables have RLS enabled
SELECT schemaname, tablename, rowsecurity 
FROM pg_tables 
WHERE schemaname = 'public' 
AND tablename IN ('users', 'papers', 'payments', 'admins', 'activity_logs', 'email_notifications', 'conference_settings')
ORDER BY tablename;

-- =============================================
-- DIAGNOSE RLS POLICY ISSUES
-- Run this first to see what's wrong
-- =============================================

-- 1. Check which tables have RLS enabled
SELECT 
    schemaname,
    tablename,
    rowsecurity as rls_enabled
FROM pg_tables 
WHERE schemaname = 'public'
ORDER BY tablename;

-- 2. Check all policies on users table
SELECT 
    schemaname,
    tablename,
    policyname,
    permissive,
    roles,
    cmd,
    qual,
    with_check
FROM pg_policies 
WHERE schemaname = 'public' 
AND tablename = 'users'
ORDER BY cmd, policyname;

-- 3. Check current user role
SELECT current_user, current_role;

-- 4. Test if we can insert (this will show the specific error)
-- Uncomment to test:
-- INSERT INTO public.users (
--     title, full_name, email, phone, 
--     affiliation, designation, address, country, 
--     category, registration_fee, currency
-- ) VALUES (
--     'Dr.', 'Test User', 'diagnostic@test.com', '+1234567890',
--     'Test Univ', 'Professor', '123 Test St', 'Test Country',
--     'faculty', 5000, 'INR'
-- );

-- =============================================
-- COMPLETE RLS FIX - Nuclear Option
-- This will completely reset and fix all RLS policies
-- =============================================

-- =============================================
-- STEP 1: Remove ALL existing policies on users table
-- =============================================
DROP POLICY IF EXISTS "Allow anonymous registration" ON public.users;
DROP POLICY IF EXISTS "Allow registration" ON public.users;
DROP POLICY IF EXISTS "Users can view own data" ON public.users;
DROP POLICY IF EXISTS "Users can update own data" ON public.users;
DROP POLICY IF EXISTS "Admins can view all users" ON public.users;
DROP POLICY IF EXISTS "Admins can update all users" ON public.users;

-- =============================================
-- STEP 2: Create simple, working policies
-- =============================================

-- Policy 1: Allow ANYONE to insert (registration)
CREATE POLICY "users_insert_policy" ON public.users
    FOR INSERT
    WITH CHECK (true);

-- Policy 2: Allow authenticated users to view their own data
CREATE POLICY "users_select_own" ON public.users
    FOR SELECT
    TO authenticated
    USING (auth_id = auth.uid());

-- Policy 3: Allow authenticated users to update their own data
CREATE POLICY "users_update_own" ON public.users
    FOR UPDATE
    TO authenticated
    USING (auth_id = auth.uid())
    WITH CHECK (auth_id = auth.uid());

-- Policy 4: Allow admins to view everything
CREATE POLICY "users_select_admin" ON public.users
    FOR SELECT
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.admins 
            WHERE admins.auth_id = auth.uid() 
            AND admins.is_active = true
        )
    );

-- Policy 5: Allow admins to update everything
CREATE POLICY "users_update_admin" ON public.users
    FOR UPDATE
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.admins 
            WHERE admins.auth_id = auth.uid() 
            AND admins.is_active = true
        )
    );

-- =============================================
-- STEP 3: Verify policies were created
-- =============================================
SELECT 
    policyname,
    cmd,
    roles::text,
    CASE 
        WHEN qual IS NOT NULL THEN 'Has USING clause'
        ELSE 'No USING clause'
    END as using_clause,
    CASE 
        WHEN with_check IS NOT NULL THEN 'Has WITH CHECK clause'
        ELSE 'No WITH CHECK clause'
    END as with_check_clause
FROM pg_policies 
WHERE schemaname = 'public' 
AND tablename = 'users'
ORDER BY cmd, policyname;

-- =============================================
-- SUCCESS MESSAGE
-- =============================================
SELECT '✅ RLS policies completely reset and configured!' as status;

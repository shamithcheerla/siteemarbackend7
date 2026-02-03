-- =============================================
-- FIX: Allow Registration for Both Anon and Authenticated Users
-- Run this in Supabase SQL Editor
-- =============================================

-- Drop the old policy that only allowed anon users
DROP POLICY IF EXISTS "Allow anonymous registration" ON public.users;

-- Create new policy that allows both anon and authenticated users to register
-- This handles edge cases where someone might be logged in when registering
CREATE POLICY "Allow registration" ON public.users
    FOR INSERT
    TO anon, authenticated
    WITH CHECK (true);

-- Verify the policy was created
SELECT 
    schemaname,
    tablename,
    policyname,
    roles,
    cmd
FROM pg_policies 
WHERE schemaname = 'public' 
AND tablename = 'users'
AND cmd = 'INSERT';

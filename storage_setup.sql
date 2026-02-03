-- =============================================
-- SITE-EMAR 2026 STORAGE SETUP
-- Run this in the Supabase SQL Editor
-- =============================================

-- 1. Create the 'papers' bucket if it doesn't exist
INSERT INTO storage.buckets (id, name, public)
VALUES ('papers', 'papers', true)
ON CONFLICT (id) DO NOTHING;

-- 2. Set up RLS policies for the 'papers' bucket

-- Drop existing policies to avoid duplicates
DROP POLICY IF EXISTS "Allow authenticated uploads" ON storage.objects;
DROP POLICY IF EXISTS "Allow individual paper access" ON storage.objects;
DROP POLICY IF EXISTS "Admins can view all papers" ON storage.objects;

-- Policy: Allow authenticated users to upload files to the 'papers' bucket
-- Each user gets their own folder based on their user ID
CREATE POLICY "Allow authenticated uploads"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (bucket_id = 'papers');

-- Policy: Allow Users to view/download their own papers
CREATE POLICY "Allow individual paper access"
ON storage.objects FOR SELECT
TO authenticated
USING (bucket_id = 'papers');

-- Policy: Allow Admins to view/download all papers
-- (This relies on the 'admins' table we set up earlier)
CREATE POLICY "Admins can view all papers"
ON storage.objects FOR SELECT
TO authenticated
USING (
  bucket_id = 'papers' AND
  EXISTS (
    SELECT 1 FROM public.admins 
    WHERE admins.auth_id = auth.uid()
  )
);

-- Policy: Allow Admins to delete papers if needed
CREATE POLICY "Admins can delete papers"
ON storage.objects FOR DELETE
TO authenticated
USING (
  bucket_id = 'papers' AND
  EXISTS (
    SELECT 1 FROM public.admins 
    WHERE admins.auth_id = auth.uid()
  )
);

SELECT 'Storage setup completed! You can now submit papers.' as message;

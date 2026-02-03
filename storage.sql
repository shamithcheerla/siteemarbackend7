-- =============================================
-- SITE-EMAR 2026 Conference Management System
-- Storage Buckets & Policies Configuration
-- =============================================

-- =============================================
-- 1. CREATE STORAGE BUCKETS
-- =============================================

-- Bucket for research paper submissions
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
    'papers',
    'papers',
    false,
    10485760, -- 10 MB in bytes
    ARRAY['application/pdf', 'application/msword', 'application/vnd.openxmlformats-officedocument.wordprocessingml.document']
)
ON CONFLICT (id) DO NOTHING;

-- Bucket for payment proof documents
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
    'payment-proofs',
    'payment-proofs',
    false,
    5242880, -- 5 MB in bytes
    ARRAY['application/pdf', 'image/jpeg', 'image/png', 'image/jpg']
)
ON CONFLICT (id) DO NOTHING;

-- Bucket for public templates and documents
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
    'templates',
    'templates',
    true, -- Public bucket
    2097152, -- 2 MB in bytes
    ARRAY['application/pdf', 'application/msword', 'application/vnd.openxmlformats-officedocument.wordprocessingml.document']
)
ON CONFLICT (id) DO NOTHING;

-- =============================================
-- 2. STORAGE POLICIES - PAPERS BUCKET
-- =============================================

-- Allow authenticated users to upload their own papers
CREATE POLICY "Users can upload own papers"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (
    bucket_id = 'papers' AND
    auth.uid()::text = (storage.foldername(name))[1]
);

-- Allow users to view their own papers
CREATE POLICY "Users can view own papers"
ON storage.objects FOR SELECT
TO authenticated
USING (
    bucket_id = 'papers' AND
    (auth.uid()::text = (storage.foldername(name))[1] OR public.is_admin())
);

-- Allow admins to view all papers
CREATE POLICY "Admins can view all papers"
ON storage.objects FOR SELECT
TO authenticated
USING (
    bucket_id = 'papers' AND
    public.is_admin()
);

-- Allow users to update their own papers (before submission)
CREATE POLICY "Users can update own papers"
ON storage.objects FOR UPDATE
TO authenticated
USING (
    bucket_id = 'papers' AND
    auth.uid()::text = (storage.foldername(name))[1]
)
WITH CHECK (
    bucket_id = 'papers' AND
    auth.uid()::text = (storage.foldername(name))[1]
);

-- Allow users to delete their own papers (before submission)
CREATE POLICY "Users can delete own papers"
ON storage.objects FOR DELETE
TO authenticated
USING (
    bucket_id = 'papers' AND
    auth.uid()::text = (storage.foldername(name))[1]
);

-- =============================================
-- 3. STORAGE POLICIES - PAYMENT PROOFS BUCKET
-- =============================================

-- Allow users to upload payment proofs
CREATE POLICY "Users can upload payment proofs"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (
    bucket_id = 'payment-proofs' AND
    auth.uid()::text = (storage.foldername(name))[1]
);

-- Allow users to view their own payment proofs
CREATE POLICY "Users can view own payment proofs"
ON storage.objects FOR SELECT
TO authenticated
USING (
    bucket_id = 'payment-proofs' AND
    (auth.uid()::text = (storage.foldername(name))[1] OR public.is_admin())
);

-- Allow admins to view all payment proofs
CREATE POLICY "Admins can view all payment proofs"
ON storage.objects FOR SELECT
TO authenticated
USING (
    bucket_id = 'payment-proofs' AND
    public.is_admin()
);

-- =============================================
-- 4. STORAGE POLICIES - TEMPLATES BUCKET (PUBLIC)
-- =============================================

-- Allow anyone to view templates
CREATE POLICY "Anyone can view templates"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'templates');

-- Only admins can upload templates
CREATE POLICY "Admins can upload templates"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (
    bucket_id = 'templates' AND
    public.is_admin()
);

-- Only admins can update templates
CREATE POLICY "Admins can update templates"
ON storage.objects FOR UPDATE
TO authenticated
USING (
    bucket_id = 'templates' AND
    public.is_admin()
);

-- Only admins can delete templates
CREATE POLICY "Admins can delete templates"
ON storage.objects FOR DELETE
TO authenticated
USING (
    bucket_id = 'templates' AND
    public.is_admin()
);

-- =============================================
-- 5. HELPER FUNCTIONS FOR STORAGE
-- =============================================

-- Function to get user's storage usage
CREATE OR REPLACE FUNCTION public.get_user_storage_usage(p_user_id UUID)
RETURNS JSON AS $$
DECLARE
    result JSON;
BEGIN
    SELECT json_build_object(
        'papers_count', (
            SELECT COUNT(*)
            FROM storage.objects
            WHERE bucket_id = 'papers'
            AND (storage.foldername(name))[1] = p_user_id::text
        ),
        'papers_size', (
            SELECT COALESCE(SUM(metadata->>'size')::bigint, 0)
            FROM storage.objects
            WHERE bucket_id = 'papers'
            AND (storage.foldername(name))[1] = p_user_id::text
        ),
        'payment_proofs_count', (
            SELECT COUNT(*)
            FROM storage.objects
            WHERE bucket_id = 'payment-proofs'
            AND (storage.foldername(name))[1] = p_user_id::text
        )
    ) INTO result;
    
    RETURN result;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to clean up orphaned files (files not linked to any paper record)
CREATE OR REPLACE FUNCTION public.cleanup_orphaned_files()
RETURNS INTEGER AS $$
DECLARE
    deleted_count INTEGER := 0;
BEGIN
    -- This should be run by admins only
    IF NOT public.is_admin() THEN
        RAISE EXCEPTION 'Unauthorized: Admin access required';
    END IF;

    -- Delete files in papers bucket that don't have corresponding paper records
    DELETE FROM storage.objects
    WHERE bucket_id = 'papers'
    AND name NOT IN (
        SELECT DISTINCT file_url 
        FROM public.papers 
        WHERE file_url IS NOT NULL
    );

    GET DIAGNOSTICS deleted_count = ROW_COUNT;
    RETURN deleted_count;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Grant execute permissions
GRANT EXECUTE ON FUNCTION public.get_user_storage_usage TO authenticated;
GRANT EXECUTE ON FUNCTION public.cleanup_orphaned_files TO authenticated;

-- =============================================
-- 6. STORAGE USAGE TRACKING
-- =============================================

-- Create view for storage statistics
CREATE OR REPLACE VIEW public.storage_stats AS
SELECT
    bucket_id,
    COUNT(*) AS file_count,
    SUM((metadata->>'size')::bigint) AS total_size_bytes,
    AVG((metadata->>'size')::bigint) AS avg_size_bytes,
    MAX((metadata->>'size')::bigint) AS max_size_bytes
FROM storage.objects
GROUP BY bucket_id;

-- Grant view access
GRANT SELECT ON public.storage_stats TO authenticated;

-- =============================================
-- NOTES FOR DEPLOYMENT
-- =============================================

/*
IMPORTANT: After running this script in Supabase SQL Editor:

1. Enable RLS on storage.objects table (should be enabled by default)
2. Upload template files to the 'templates' bucket:
   - MQUBIT 2026 Abstract Template.doc
   - Copyright Consent Form.docx

3. Test file upload with a sample user account

4. Verify bucket creation in Supabase Dashboard:
   Storage > Buckets should show:
   - papers (private, 10MB limit)
   - payment-proofs (private, 5MB limit)
   - templates (public, 2MB limit)

5. Test RLS policies:
   - Users can only access their own files
   - Admins can access all files
   - Public can access templates

6. Monitor storage usage with:
   SELECT * FROM public.storage_stats;
*/
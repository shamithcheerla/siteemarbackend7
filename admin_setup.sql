-- =============================================
-- ADMIN SETUP FOR SITE-EMAR 2026
-- Single Admin Account Configuration
-- =============================================

-- This script should be run AFTER creating the admin user in Supabase Auth Dashboard

-- =============================================
-- INSTRUCTIONS:
-- =============================================
-- 1. Go to your Supabase Dashboard: https://app.supabase.com
-- 2. Navigate to: Authentication → Users
-- 3. Click "Add User" → "Create new user"
-- 4. Fill in:
--    Email: convener.siteemar2026@sasi.ac.in
--    Password: (create a strong password and save it!)
--    Auto Confirm Email: ✅ CHECK THIS
-- 5. Click "Create user"
-- 6. COPY THE USER UUID from the users table
-- 7. Replace 'PASTE-YOUR-ADMIN-UUID-HERE' below with the actual UUID
-- 8. Run this SQL script

-- =============================================
-- INSERT OR UPDATE ADMIN RECORD
-- =============================================

INSERT INTO public.admins (
    auth_id,
    email,
    full_name,
    role,
    is_active
) VALUES (
    '8ec023dc-d0b1-40f0-b36f-2b24dd917433',  -- UUID from your error message
    'convener.siteemar2026@sasi.ac.in',
    'SITE-EMAR Admin',
    'super_admin',
    true
)
ON CONFLICT (email) DO UPDATE
SET 
    auth_id = EXCLUDED.auth_id,
    is_active = true,
    updated_at = NOW();

-- =============================================
-- VERIFY ADMIN WAS CREATED
-- =============================================

-- Run this query to verify:
SELECT * FROM public.admins WHERE email = 'convener.siteemar2026@sasi.ac.in';

-- You should see one row with:
-- - email: convener.siteemar2026@sasi.ac.in
-- - full_name: SITE-EMAR Admin
-- - role: super_admin
-- - is_active: true

-- =============================================
-- ADMIN LOGIN CREDENTIALS
-- =============================================

/*
After running this script, you can login with:

Email: convener.siteemar2026@sasi.ac.in
Password: (the password you created in step 4)

Login at: https://your-domain.com/login.html
Will redirect to: https://your-domain.com/admin.html

⚠️ IMPORTANT: 
- Save the admin password securely!
- This is the ONLY admin account
- Do not share credentials
- Use password manager for security
*/

-- =============================================
-- NOTES
-- =============================================

/*
SINGLE ADMIN SETUP:
- Only ONE admin account for the conference
- All admin notifications sent to: convener.siteemar2026@sasi.ac.in
- Full super_admin privileges
- Can review papers, manage users, view statistics

NO ADDITIONAL ADMINS NEEDED:
- This script creates only one admin
- If you need to add more admins in future, repeat steps 1-8
- Change role to 'admin' or 'reviewer' for limited privileges

DEBUG-LOGIN.HTML:
- Can be deleted after confirming login works
- Was used for testing authentication
- Not needed in production
*/

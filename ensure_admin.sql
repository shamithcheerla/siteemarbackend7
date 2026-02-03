-- =============================================
-- FINAL ADMIN CONFIGURATION: SITE-EMAR 2026
-- =============================================

-- CREDENTIALS TO USE:
-- Email: convener.siteemar2026@sasi.ac.in
-- Pass: 9440576225

-- STEP 1: Sign up/Create the user
-- ---------------------------------------------
-- If you haven't already, please create this user in 
-- your Supabase Dashboard (Authentication -> Users -> Add User)
-- or simply sign up on your website's registration page.

-- STEP 2: Run this SQL
-- ---------------------------------------------
-- Once the user is created, run the following script 
-- in the Supabase SQL Editor:

DO $$
DECLARE
    v_auth_id UUID;
    v_email TEXT := 'convener.siteemar2026@sasi.ac.in';
BEGIN
    -- Look for the user in the auth.users table
    SELECT id INTO v_auth_id FROM auth.users WHERE email = v_email;

    IF v_auth_id IS NULL THEN
        RAISE EXCEPTION 'User % not found. Please create the user in Supabase Auth first.', v_email;
    ELSE
        -- Insert or Update the admins table
        INSERT INTO public.admins (
            auth_id, 
            email, 
            full_name, 
            role,
            is_active
        )
        VALUES (
            v_auth_id, 
            v_email, 
            'Conference Convener', 
            'super_admin',
            true
        )
        ON CONFLICT (email) DO UPDATE 
        SET auth_id = EXCLUDED.auth_id, 
            role = 'super_admin',
            is_active = true,
            updated_at = NOW();
            
        RAISE NOTICE 'SUCCESS: % is now configured as a super_admin.', v_email;
    END IF;
END $$;

-- STEP 3: Verify
-- ---------------------------------------------
-- SELECT * FROM public.admins WHERE email = 'convener.siteemar2026@sasi.ac.in';

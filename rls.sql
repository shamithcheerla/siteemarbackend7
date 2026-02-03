-- =============================================
-- SITE-EMAR 2026 ROW LEVEL SECURITY POLICIES
-- Comprehensive Security for All Tables
-- =============================================

-- Enable RLS on all tables
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.admins ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.papers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.abstracts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.activity_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.email_notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.settings ENABLE ROW LEVEL SECURITY;

-- =============================================
-- HELPER FUNCTIONS FOR RLS
-- =============================================

-- Check if current user is an admin
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN AS $$
BEGIN
    RETURN EXISTS (
        SELECT 1 FROM public.admins 
        WHERE auth_id = auth.uid() 
        AND is_active = true
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Check if current user is a super admin
CREATE OR REPLACE FUNCTION public.is_super_admin()
RETURNS BOOLEAN AS $$
BEGIN
    RETURN EXISTS (
        SELECT 1 FROM public.admins 
        WHERE auth_id = auth.uid() 
        AND role = 'super_admin'
        AND is_active = true
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Get current user's ID from users table
CREATE OR REPLACE FUNCTION public.get_current_user_id()
RETURNS UUID AS $$
BEGIN
    RETURN (
        SELECT id FROM public.users 
        WHERE auth_id = auth.uid()
        LIMIT 1
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- =============================================
-- USERS TABLE POLICIES
-- =============================================

-- Policy: Users can view their own profile
CREATE POLICY "Users can view own profile"
ON public.users FOR SELECT
USING (auth_id = auth.uid());

-- Policy: Users can update their own profile
CREATE POLICY "Users can update own profile"
ON public.users FOR UPDATE
USING (auth_id = auth.uid())
WITH CHECK (auth_id = auth.uid());

-- Policy: Anyone can insert (for registration)
CREATE POLICY "Anyone can register"
ON public.users FOR INSERT
WITH CHECK (true);

-- Policy: Admins can view all users
CREATE POLICY "Admins can view all users"
ON public.users FOR SELECT
USING (public.is_admin());

-- Policy: Admins can update any user
CREATE POLICY "Admins can update any user"
ON public.users FOR UPDATE
USING (public.is_admin());

-- Policy: Super admins can delete users
CREATE POLICY "Super admins can delete users"
ON public.users FOR DELETE
USING (public.is_super_admin());

-- =============================================
-- ADMINS TABLE POLICIES
-- =============================================

-- Policy: Admins can view admin list
CREATE POLICY "Admins can view admin list"
ON public.admins FOR SELECT
USING (public.is_admin());

-- Policy: Only super admins can manage admins
CREATE POLICY "Super admins can manage admins"
ON public.admins FOR ALL
USING (public.is_super_admin());

-- =============================================
-- PAPERS TABLE POLICIES
-- =============================================

-- Policy: Users can view their own papers
CREATE POLICY "Users can view own papers"
ON public.papers FOR SELECT
USING (user_id = public.get_current_user_id());

-- Policy: Users can insert their own papers
CREATE POLICY "Users can submit papers"
ON public.papers FOR INSERT
WITH CHECK (user_id = public.get_current_user_id());

-- Policy: Users can update their own pending papers
CREATE POLICY "Users can update own pending papers"
ON public.papers FOR UPDATE
USING (
    user_id = public.get_current_user_id() 
    AND status IN ('pending', 'revision_required')
);

-- Policy: Admins can view all papers
CREATE POLICY "Admins can view all papers"
ON public.papers FOR SELECT
USING (public.is_admin());

-- Policy: Admins can update any paper (for review)
CREATE POLICY "Admins can update papers"
ON public.papers FOR UPDATE
USING (public.is_admin());

-- Policy: Admins can delete papers
CREATE POLICY "Admins can delete papers"
ON public.papers FOR DELETE
USING (public.is_admin());

-- =============================================
-- PAYMENTS TABLE POLICIES
-- =============================================

-- Policy: Users can view their own payments
CREATE POLICY "Users can view own payments"
ON public.payments FOR SELECT
USING (user_id = public.get_current_user_id());

-- Policy: Users can insert payments
CREATE POLICY "Users can create payments"
ON public.payments FOR INSERT
WITH CHECK (user_id = public.get_current_user_id());

-- Policy: Admins can view all payments
CREATE POLICY "Admins can view all payments"
ON public.payments FOR SELECT
USING (public.is_admin());

-- Policy: Admins can update payments
CREATE POLICY "Admins can update payments"
ON public.payments FOR UPDATE
USING (public.is_admin());

-- =============================================
-- ABSTRACTS TABLE POLICIES
-- =============================================

-- Policy: Users can view their own abstracts
CREATE POLICY "Users can view own abstracts"
ON public.abstracts FOR SELECT
USING (user_id = public.get_current_user_id());

-- Policy: Users can submit abstracts
CREATE POLICY "Users can submit abstracts"
ON public.abstracts FOR INSERT
WITH CHECK (user_id = public.get_current_user_id());

-- Policy: Users can update their own abstracts
CREATE POLICY "Users can update own abstracts"
ON public.abstracts FOR UPDATE
USING (user_id = public.get_current_user_id());

-- Policy: Admins can view all abstracts
CREATE POLICY "Admins can view all abstracts"
ON public.abstracts FOR SELECT
USING (public.is_admin());

-- Policy: Admins can update abstracts
CREATE POLICY "Admins can update abstracts"
ON public.abstracts FOR UPDATE
USING (public.is_admin());

-- =============================================
-- ACTIVITY LOGS TABLE POLICIES
-- =============================================

-- Policy: Users can view their own activity
CREATE POLICY "Users can view own activity"
ON public.activity_logs FOR SELECT
USING (user_id = public.get_current_user_id());

-- Policy: Anyone can insert logs
CREATE POLICY "Anyone can create logs"
ON public.activity_logs FOR INSERT
WITH CHECK (true);

-- Policy: Admins can view all activity
CREATE POLICY "Admins can view all activity"
ON public.activity_logs FOR SELECT
USING (public.is_admin());

-- =============================================
-- EMAIL NOTIFICATIONS TABLE POLICIES
-- =============================================

-- Policy: Only admins can view email logs
CREATE POLICY "Admins can view emails"
ON public.email_notifications FOR SELECT
USING (public.is_admin());

-- Policy: System can insert emails
CREATE POLICY "System can create emails"
ON public.email_notifications FOR INSERT
WITH CHECK (true);

-- Policy: Admins can update email status
CREATE POLICY "Admins can update emails"
ON public.email_notifications FOR UPDATE
USING (public.is_admin());

-- =============================================
-- SETTINGS TABLE POLICIES
-- =============================================

-- Policy: Everyone can read settings
CREATE POLICY "Everyone can read settings"
ON public.settings FOR SELECT
USING (true);

-- Policy: Only super admins can modify settings
CREATE POLICY "Super admins can modify settings"
ON public.settings FOR ALL
USING (public.is_super_admin());

-- =============================================
-- SERVICE ROLE BYPASS (for server-side operations)
-- =============================================

-- Note: The service role automatically bypasses RLS
-- This is used for server-side operations like:
-- - Sending emails
-- - Payment verification callbacks
-- - Scheduled jobs

-- =============================================
-- ADDITIONAL SECURITY MEASURES
-- =============================================

-- Prevent users from changing their auth_id
CREATE OR REPLACE FUNCTION prevent_auth_id_change()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.auth_id IS DISTINCT FROM NEW.auth_id THEN
        RAISE EXCEPTION 'Cannot change auth_id';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER prevent_users_auth_id_change
    BEFORE UPDATE ON public.users
    FOR EACH ROW EXECUTE FUNCTION prevent_auth_id_change();

-- Prevent non-admins from changing paper status
CREATE OR REPLACE FUNCTION check_paper_status_change()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.status IS DISTINCT FROM NEW.status THEN
        IF NOT public.is_admin() THEN
            RAISE EXCEPTION 'Only admins can change paper status';
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER check_paper_status_update
    BEFORE UPDATE ON public.papers
    FOR EACH ROW EXECUTE FUNCTION check_paper_status_change();

-- =============================================
-- AUDIT TRIGGER FOR SENSITIVE CHANGES
-- =============================================

CREATE OR REPLACE FUNCTION audit_sensitive_changes()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'UPDATE' THEN
        IF TG_TABLE_NAME = 'papers' AND OLD.status IS DISTINCT FROM NEW.status THEN
            INSERT INTO public.activity_logs (
                admin_id, action, entity_type, entity_id, 
                description, old_values, new_values
            ) VALUES (
                (SELECT id FROM public.admins WHERE auth_id = auth.uid()),
                'status_change',
                'paper',
                NEW.id,
                'Paper status changed from ' || OLD.status || ' to ' || NEW.status,
                jsonb_build_object('status', OLD.status),
                jsonb_build_object('status', NEW.status)
            );
        END IF;
        
        IF TG_TABLE_NAME = 'payments' AND OLD.status IS DISTINCT FROM NEW.status THEN
            INSERT INTO public.activity_logs (
                admin_id, action, entity_type, entity_id,
                description, old_values, new_values
            ) VALUES (
                (SELECT id FROM public.admins WHERE auth_id = auth.uid()),
                'payment_status_change',
                'payment',
                NEW.id,
                'Payment status changed from ' || OLD.status || ' to ' || NEW.status,
                jsonb_build_object('status', OLD.status),
                jsonb_build_object('status', NEW.status)
            );
        END IF;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER audit_paper_changes
    AFTER UPDATE ON public.papers
    FOR EACH ROW EXECUTE FUNCTION audit_sensitive_changes();

CREATE TRIGGER audit_payment_changes
    AFTER UPDATE ON public.payments
    FOR EACH ROW EXECUTE FUNCTION audit_sensitive_changes();
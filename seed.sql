-- =============================================
-- SITE-EMAR 2026 Conference Management System
-- Seed Data for Testing and Development
-- =============================================

-- =============================================
-- 1. CREATE ADMIN ACCOUNT
-- =============================================

-- NOTE: You'll need to create the auth user first in Supabase Dashboard
-- Then update the UUID below with the actual auth user ID

-- Example admin account (replace UUID after creating auth user)
-- Email: admin@site-emar.org
-- Password: (set in Supabase Auth)

/*
INSERT INTO public.admins (auth_user_id, email, full_name, role, is_active)
VALUES (
    'YOUR-ADMIN-AUTH-UUID-HERE', -- Replace with actual UUID from auth.users
    'admin@site-emar.org',
    'System Administrator',
    'super_admin',
    true
);
*/

-- =============================================
-- 2. UPDATE CONFERENCE SETTINGS
-- =============================================

-- Update admin email in conference settings
UPDATE public.conference_settings
SET setting_value = 'convener.siteemar2026@sasi.ac.in'
WHERE setting_key = 'admin_email';

-- Insert admin email setting if it doesn't exist
INSERT INTO public.conference_settings (setting_key, setting_value, setting_type, description)
VALUES ('admin_email', 'convener.siteemar2026@sasi.ac.in', 'string', 'Primary admin email for notifications')
ON CONFLICT (setting_key) DO UPDATE
SET setting_value = 'convener.siteemar2026@sasi.ac.in';

-- Add conference email settings
INSERT INTO public.conference_settings (setting_key, setting_value, setting_type, description)
VALUES
    ('conference_email', 'convener.siteemar2026@sasi.ac.in', 'string', 'Conference contact email'),
    ('send_registration_emails', 'true', 'boolean', 'Send confirmation emails on registration'),
    ('send_submission_emails', 'true', 'boolean', 'Send confirmation emails on paper submission'),
    ('send_admin_notifications', 'true', 'boolean', 'Send notifications to admin on new submissions'),
    ('email_from_name', 'SITE-EMAR 2026', 'string', 'Email sender name')
ON CONFLICT (setting_key) DO NOTHING;

-- =============================================
-- 3. SAMPLE TEST USER (OPTIONAL - FOR TESTING)
-- =============================================

/*
-- After creating a test user in Supabase Auth, add them here:

INSERT INTO public.users (
    auth_user_id,
    title,
    full_name,
    email,
    phone,
    affiliation,
    designation,
    address,
    country,
    city,
    category,
    registration_fee,
    currency,
    payment_completed,
    newsletter_subscribed
) VALUES (
    'YOUR-TEST-USER-AUTH-UUID-HERE', -- Replace with actual UUID
    'Dr.',
    'Test User',
    'test@example.com',
    '+91-9876543210',
    'Test University',
    'Professor',
    '123 Test Street, Test City',
    'India',
    'Hyderabad',
    'faculty',
    5000.00,
    'INR',
    true,
    true
);
*/

-- =============================================
-- 4. EMAIL TEMPLATES CONFIGURATION
-- =============================================

-- Create email templates table
CREATE TABLE IF NOT EXISTS public.email_templates (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    template_name VARCHAR(100) UNIQUE NOT NULL,
    subject VARCHAR(500) NOT NULL,
    body TEXT NOT NULL,
    variables TEXT[], -- Array of available variables like {name}, {email}, etc.
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Insert default email templates
INSERT INTO public.email_templates (template_name, subject, body, variables) VALUES
(
    'registration_confirmation',
    'Registration Confirmation - SITE-EMAR 2026',
    'Dear {title} {full_name},

Thank you for registering for SITE-EMAR 2026!

Registration Details:
- Name: {full_name}
- Email: {email}
- Category: {category}
- Registration Fee: {currency} {fee}

{payment_status_message}

Important Dates:
- Paper Submission Deadline: March 31, 2026
- Conference Dates: To be announced

For any queries, please contact us at: convener.siteemar2026@sasi.ac.in

Best regards,
SITE-EMAR 2026 Organizing Committee',
    ARRAY['title', 'full_name', 'email', 'category', 'currency', 'fee', 'payment_status_message']
),
(
    'paper_submission_confirmation',
    'Paper Submission Received - SITE-EMAR 2026',
    'Dear {title} {full_name},

Your paper has been successfully submitted to SITE-EMAR 2026!

Paper Details:
- Title: {paper_title}
- Submission Date: {submission_date}
- Submission ID: {paper_id}

Your paper is now under review. You will be notified once the review process is complete.

You can track the status of your submission by logging into your account.

For any queries, please contact us at: convener.siteemar2026@sasi.ac.in

Best regards,
SITE-EMAR 2026 Organizing Committee',
    ARRAY['title', 'full_name', 'paper_title', 'submission_date', 'paper_id']
),
(
    'admin_new_submission',
    'New Paper Submission - SITE-EMAR 2026',
    'New paper submission received:

Submitted By: {user_name}
Email: {user_email}
Paper Title: {paper_title}
Submission Date: {submission_date}
Submission ID: {paper_id}

Please review this submission in the admin dashboard.

Direct Link: {admin_dashboard_url}',
    ARRAY['user_name', 'user_email', 'paper_title', 'submission_date', 'paper_id', 'admin_dashboard_url']
),
(
    'paper_status_update',
    'Paper Status Update - SITE-EMAR 2026',
    'Dear {title} {full_name},

The status of your paper submission has been updated.

Paper Title: {paper_title}
New Status: {status}

{reviewer_comments}

For any queries, please contact us at: convener.siteemar2026@sasi.ac.in

Best regards,
SITE-EMAR 2026 Organizing Committee',
    ARRAY['title', 'full_name', 'paper_title', 'status', 'reviewer_comments']
),
(
    'payment_confirmation',
    'Payment Received - SITE-EMAR 2026',
    'Dear {title} {full_name},

Your payment has been successfully received!

Payment Details:
- Amount: {currency} {amount}
- Payment ID: {payment_id}
- Payment Date: {payment_date}
- Payment Method: {payment_method}

Your registration is now complete.

For any queries, please contact us at: convener.siteemar2026@sasi.ac.in

Best regards,
SITE-EMAR 2026 Organizing Committee',
    ARRAY['title', 'full_name', 'currency', 'amount', 'payment_id', 'payment_date', 'payment_method']
);

-- Create trigger to update email templates updated_at
CREATE TRIGGER update_email_templates_updated_at
    BEFORE UPDATE ON public.email_templates
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Grant permissions
GRANT SELECT ON public.email_templates TO authenticated;
GRANT ALL ON public.email_templates TO postgres;

-- =============================================
-- 5. SAMPLE PAPER CATEGORIES (IF NEEDED)
-- =============================================

-- Create paper categories table if you want predefined categories
CREATE TABLE IF NOT EXISTS public.paper_categories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    category_name VARCHAR(200) NOT NULL UNIQUE,
    category_description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    display_order INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Insert sample categories
INSERT INTO public.paper_categories (category_name, category_description, display_order) VALUES
('Artificial Intelligence', 'AI, Machine Learning, Deep Learning', 1),
('Data Science', 'Big Data, Analytics, Visualization', 2),
('Internet of Things', 'IoT, Embedded Systems, Smart Devices', 3),
('Cybersecurity', 'Network Security, Cryptography, Privacy', 4),
('Cloud Computing', 'Cloud Infrastructure, Virtualization, Edge Computing', 5),
('Software Engineering', 'Development Methodologies, Testing, DevOps', 6),
('Computer Networks', 'Networking, Protocols, Communication Systems', 7),
('Other', 'Other computer science topics', 99);

-- Grant permissions
GRANT SELECT ON public.paper_categories TO public;

-- =============================================
-- 6. STATISTICS & REPORTING FUNCTIONS
-- =============================================

-- Function to get conference statistics
CREATE OR REPLACE FUNCTION public.get_conference_statistics()
RETURNS JSON AS $$
DECLARE
    result JSON;
BEGIN
    SELECT json_build_object(
        'total_registrations', (SELECT COUNT(*) FROM public.users WHERE is_deleted = FALSE),
        'total_papers', (SELECT COUNT(*) FROM public.papers),
        'total_revenue', (SELECT SUM(registration_fee) FROM public.users WHERE payment_completed = TRUE),
        'pending_reviews', (SELECT COUNT(*) FROM public.papers WHERE status = 'pending'),
        'accepted_papers', (SELECT COUNT(*) FROM public.papers WHERE status = 'accepted'),
        'rejected_papers', (SELECT COUNT(*) FROM public.papers WHERE status = 'rejected'),
        'registrations_by_category', (
            SELECT json_object_agg(category, count)
            FROM (
                SELECT category, COUNT(*) as count
                FROM public.users
                WHERE is_deleted = FALSE
                GROUP BY category
            ) t
        ),
        'last_updated', NOW()
    ) INTO result;
    
    RETURN result;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

GRANT EXECUTE ON FUNCTION public.get_conference_statistics TO authenticated;

-- =============================================
-- DEPLOYMENT NOTES
-- =============================================

/*
TO DEPLOY THIS SEED DATA:

1. Run schema.sql first
2. Run rls.sql second
3. Run storage.sql third
4. Then run this seed.sql file

AFTER DEPLOYMENT:

1. Create admin user in Supabase Auth Dashboard:
   - Go to Authentication > Users > Add User
   - Email: admin@site-emar.org (or your preferred email)
   - Password: (create a strong password)
   - Copy the UUID of the created user

2. Uncomment and update the admin INSERT statement above with the UUID

3. Test email templates by querying:
   SELECT * FROM public.email_templates;

4. Verify conference settings:
   SELECT * FROM public.conference_settings WHERE setting_key LIKE '%email%';

5. Test statistics function:
   SELECT public.get_conference_statistics();

ADMIN EMAIL:
All notifications will be sent to: convener.siteemar2026@sasi.ac.in
*/
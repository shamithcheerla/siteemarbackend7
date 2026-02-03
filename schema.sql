-- =============================================
-- SITE-EMAR 2026 CONFERENCE DATABASE SCHEMA
-- Complete PostgreSQL Schema for Supabase
-- =============================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =============================================
-- 0. CONFERENCE SETTINGS TABLE
-- =============================================
CREATE TABLE IF NOT EXISTS public.conference_settings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    setting_key VARCHAR(100) UNIQUE NOT NULL,
    setting_value TEXT NOT NULL,
    setting_type VARCHAR(50) DEFAULT 'string' CHECK (setting_type IN ('string', 'number', 'boolean', 'json')),
    description TEXT,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =============================================
-- 1. USERS TABLE (Registered Participants)
-- =============================================
CREATE TABLE IF NOT EXISTS public.users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    auth_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    
    -- Personal Information
    title VARCHAR(20) NOT NULL CHECK (title IN ('Prof.', 'Dr.', 'Mr.', 'Mrs.', 'Miss', 'Other')),
    full_name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    phone VARCHAR(50) NOT NULL,
    
    -- Professional Details
    affiliation VARCHAR(500) NOT NULL,
    designation VARCHAR(100) NOT NULL CHECK (designation IN (
        'Professor', 'Associate Professor', 'Assistant Professor', 
        'Scientist', 'Post Doctorate Fellow', 'PhD Student', 'Other'
    )),
    address TEXT NOT NULL,
    country VARCHAR(100) NOT NULL,
    city VARCHAR(100),
    
    -- Registration Details
    category VARCHAR(50) NOT NULL CHECK (category IN ('student', 'faculty', 'industry', 'listener')),
    registration_fee DECIMAL(10, 2) DEFAULT 0,
    currency VARCHAR(10) DEFAULT 'INR',
    
    -- Status Flags
    payment_completed BOOLEAN DEFAULT FALSE,
    email_verified BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    
    -- Timestamps
    registration_date TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    -- Newsletter subscription
    newsletter_subscribed BOOLEAN DEFAULT FALSE
);

-- Create index for faster lookups
CREATE INDEX idx_users_email ON public.users(email);
CREATE INDEX idx_users_auth_id ON public.users(auth_id);
CREATE INDEX idx_users_category ON public.users(category);
CREATE INDEX idx_users_payment ON public.users(payment_completed);

-- =============================================
-- 2. ADMINS TABLE
-- =============================================
CREATE TABLE IF NOT EXISTS public.admins (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    auth_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    email VARCHAR(255) UNIQUE NOT NULL,
    full_name VARCHAR(255) NOT NULL,
    role VARCHAR(50) DEFAULT 'admin' CHECK (role IN ('admin', 'super_admin', 'reviewer')),
    is_active BOOLEAN DEFAULT TRUE,
    last_login TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Insert default admin (convener.siteemar2026@sasi.ac.in)
-- Note: Password will be set via Supabase Auth
INSERT INTO public.admins (email, full_name, role) 
VALUES ('convener.siteemar2026@sasi.ac.in', 'Conference Convener', 'super_admin')
ON CONFLICT (email) DO NOTHING;

-- =============================================
-- 3. PAPERS TABLE (Submissions)
-- =============================================
CREATE TABLE IF NOT EXISTS public.papers (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    -- User Reference
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    user_name VARCHAR(255) NOT NULL,
    user_email VARCHAR(255) NOT NULL,
    
    -- Paper Details
    paper_title VARCHAR(500),
    abstract TEXT,
    keywords TEXT[],
    
    -- File Information
    file_name VARCHAR(255) NOT NULL,
    file_url TEXT NOT NULL,
    file_size_bytes BIGINT,
    file_type VARCHAR(50) DEFAULT 'application/pdf',
    
    -- Submission Tracking
    submission_date TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    last_modified TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    version INTEGER DEFAULT 1,
    
    -- Review Status
    status VARCHAR(50) DEFAULT 'pending' CHECK (status IN ('pending', 'under_review', 'accepted', 'rejected', 'revision_required')),
    reviewed_by UUID REFERENCES public.admins(id),
    reviewer_name VARCHAR(255),
    review_date TIMESTAMP WITH TIME ZONE,
    review_comments TEXT,
    
    -- Additional Metadata
    presentation_type VARCHAR(50) CHECK (presentation_type IN ('oral', 'poster', NULL)),
    session_assigned VARCHAR(255),
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes for papers
CREATE INDEX idx_papers_user_id ON public.papers(user_id);
CREATE INDEX idx_papers_status ON public.papers(status);
CREATE INDEX idx_papers_submission_date ON public.papers(submission_date DESC);

-- =============================================
-- 4. PAYMENTS TABLE
-- =============================================
CREATE TABLE IF NOT EXISTS public.payments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    -- User Reference
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    user_email VARCHAR(255) NOT NULL,
    
    -- Payment Details
    amount DECIMAL(10, 2) NOT NULL,
    currency VARCHAR(10) DEFAULT 'INR',
    category VARCHAR(50) NOT NULL,
    
    -- Payment Method
    payment_method VARCHAR(50) NOT NULL CHECK (payment_method IN ('razorpay', 'upi', 'bank_transfer', 'manual')),
    
    -- Razorpay Fields
    razorpay_order_id VARCHAR(255),
    razorpay_payment_id VARCHAR(255),
    razorpay_signature VARCHAR(500),
    
    -- Manual Payment Fields
    payment_proof_url TEXT,
    payment_proof_filename VARCHAR(255),
    transaction_reference VARCHAR(255),
    
    -- Status
    status VARCHAR(50) DEFAULT 'pending' CHECK (status IN ('pending', 'processing', 'completed', 'failed', 'refunded')),
    verified_by UUID REFERENCES public.admins(id),
    verified_at TIMESTAMP WITH TIME ZONE,
    verification_notes TEXT,
    
    -- Timestamps
    payment_date TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes for payments
CREATE INDEX idx_payments_user_id ON public.payments(user_id);
CREATE INDEX idx_payments_status ON public.payments(status);
CREATE INDEX idx_payments_razorpay ON public.payments(razorpay_payment_id);

-- =============================================
-- 5. ABSTRACTS TABLE (Separate from Papers)
-- =============================================
CREATE TABLE IF NOT EXISTS public.abstracts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    paper_id UUID REFERENCES public.papers(id) ON DELETE SET NULL,
    
    title VARCHAR(500) NOT NULL,
    content TEXT NOT NULL,
    word_count INTEGER,
    
    -- Authors (can have multiple)
    authors JSONB DEFAULT '[]',
    
    -- Status
    status VARCHAR(50) DEFAULT 'submitted' CHECK (status IN ('submitted', 'approved', 'rejected')),
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =============================================
-- 6. ACTIVITY LOGS TABLE (Audit Trail)
-- =============================================
CREATE TABLE IF NOT EXISTS public.activity_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    -- Who performed the action
    user_id UUID REFERENCES public.users(id) ON DELETE SET NULL,
    admin_id UUID REFERENCES public.admins(id) ON DELETE SET NULL,
    user_email VARCHAR(255),
    
    -- What action was performed
    action VARCHAR(100) NOT NULL,
    entity_type VARCHAR(50) NOT NULL, -- 'user', 'paper', 'payment', etc.
    entity_id UUID,
    
    -- Details
    description TEXT,
    old_values JSONB,
    new_values JSONB,
    
    -- Request Info
    ip_address INET,
    user_agent TEXT,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Index for activity logs
CREATE INDEX idx_activity_logs_user ON public.activity_logs(user_id);
CREATE INDEX idx_activity_logs_created ON public.activity_logs(created_at DESC);

-- =============================================
-- 7. EMAIL NOTIFICATIONS TABLE
-- =============================================
CREATE TABLE IF NOT EXISTS public.email_notifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    recipient_email VARCHAR(255) NOT NULL,
    recipient_name VARCHAR(255),
    
    email_type VARCHAR(100) NOT NULL, -- 'registration', 'paper_submitted', 'paper_accepted', etc.
    subject VARCHAR(500) NOT NULL,
    body TEXT NOT NULL,
    
    status VARCHAR(50) DEFAULT 'pending' CHECK (status IN ('pending', 'sent', 'failed')),
    sent_at TIMESTAMP WITH TIME ZONE,
    error_message TEXT,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =============================================
-- 8. CONFERENCE SETTINGS TABLE
-- =============================================
CREATE TABLE IF NOT EXISTS public.settings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    key VARCHAR(100) UNIQUE NOT NULL,
    value JSONB NOT NULL,
    description TEXT,
    updated_by UUID REFERENCES public.admins(id),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Insert default settings
INSERT INTO public.settings (key, value, description) VALUES
    ('registration_fees', '{
        "INR": {"student": 4000, "faculty": 5000, "industry": 7000, "listener": 2000},
        "USD": {"student": 100, "faculty": 150, "industry": 200, "listener": 50}
    }', 'Registration fees by category and currency'),
    
    ('registration_open', 'true', 'Whether registration is currently open'),
    
    ('submission_deadline', '"2026-01-15T23:59:59Z"', 'Paper submission deadline'),
    
    ('razorpay_config', '{
        "key_id": "YOUR_RAZORPAY_KEY_ID",
        "currency": "INR",
        "name": "SITE-EMAR 2026",
        "description": "Conference Registration Fee"
    }', 'Razorpay payment configuration'),
    
    ('email_config', '{
        "from_email": "noreply@sasi.ac.in",
        "from_name": "SITE-EMAR 2026"
    }', 'Email configuration')
ON CONFLICT (key) DO NOTHING;

-- =============================================
-- FUNCTIONS & TRIGGERS
-- =============================================

-- Function to update 'updated_at' timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Apply trigger to all tables with updated_at
CREATE TRIGGER update_users_updated_at
    BEFORE UPDATE ON public.users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_admins_updated_at
    BEFORE UPDATE ON public.admins
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_papers_updated_at
    BEFORE UPDATE ON public.papers
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_payments_updated_at
    BEFORE UPDATE ON public.payments
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_abstracts_updated_at
    BEFORE UPDATE ON public.abstracts
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Function to log activity
CREATE OR REPLACE FUNCTION log_activity(
    p_user_id UUID,
    p_admin_id UUID,
    p_action VARCHAR,
    p_entity_type VARCHAR,
    p_entity_id UUID,
    p_description TEXT DEFAULT NULL
)
RETURNS UUID AS $$
DECLARE
    log_id UUID;
BEGIN
    INSERT INTO public.activity_logs (user_id, admin_id, action, entity_type, entity_id, description)
    VALUES (p_user_id, p_admin_id, p_action, p_entity_type, p_entity_id, p_description)
    RETURNING id INTO log_id;
    
    RETURN log_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to get user statistics
CREATE OR REPLACE FUNCTION get_user_statistics()
RETURNS JSON AS $$
DECLARE
    result JSON;
BEGIN
    SELECT json_build_object(
        'total_users', (SELECT COUNT(*) FROM public.users),
        'students', (SELECT COUNT(*) FROM public.users WHERE category = 'student'),
        'faculty', (SELECT COUNT(*) FROM public.users WHERE category = 'faculty'),
        'industry', (SELECT COUNT(*) FROM public.users WHERE category = 'industry'),
        'listeners', (SELECT COUNT(*) FROM public.users WHERE category = 'listener'),
        'payments_completed', (SELECT COUNT(*) FROM public.users WHERE payment_completed = true),
        'payments_pending', (SELECT COUNT(*) FROM public.users WHERE payment_completed = false)
    ) INTO result;
    
    RETURN result;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to get paper statistics
CREATE OR REPLACE FUNCTION get_paper_statistics()
RETURNS JSON AS $$
DECLARE
    result JSON;
BEGIN
    SELECT json_build_object(
        'total_papers', (SELECT COUNT(*) FROM public.papers),
        'pending', (SELECT COUNT(*) FROM public.papers WHERE status = 'pending'),
        'under_review', (SELECT COUNT(*) FROM public.papers WHERE status = 'under_review'),
        'accepted', (SELECT COUNT(*) FROM public.papers WHERE status = 'accepted'),
        'rejected', (SELECT COUNT(*) FROM public.papers WHERE status = 'rejected'),
        'revision_required', (SELECT COUNT(*) FROM public.papers WHERE status = 'revision_required')
    ) INTO result;
    
    RETURN result;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- =============================================
-- VIEWS FOR DASHBOARD
-- =============================================

-- View for admin dashboard - paper submissions with user info
CREATE OR REPLACE VIEW public.paper_submissions_view AS
SELECT 
    p.id,
    p.user_id,
    p.user_name,
    p.user_email,
    p.paper_title,
    p.abstract,
    p.file_name,
    p.file_url,
    p.submission_date,
    p.status,
    p.reviewed_by,
    p.reviewer_name,
    p.review_date,
    p.review_comments,
    u.affiliation,
    u.category,
    u.country
FROM public.papers p
LEFT JOIN public.users u ON p.user_id = u.id
ORDER BY p.submission_date DESC;

-- View for payment summary
CREATE OR REPLACE VIEW public.payment_summary_view AS
SELECT 
    pay.id,
    pay.user_id,
    pay.user_email,
    u.full_name,
    u.category,
    pay.amount,
    pay.currency,
    pay.payment_method,
    pay.status,
    pay.razorpay_payment_id,
    pay.created_at
FROM public.payments pay
LEFT JOIN public.users u ON pay.user_id = u.id
ORDER BY pay.created_at DESC;

-- =============================================
-- GRANT PERMISSIONS
-- =============================================

-- Grant usage on schema
GRANT USAGE ON SCHEMA public TO anon, authenticated;

-- Grant access to tables
GRANT ALL ON public.users TO authenticated;
GRANT ALL ON public.papers TO authenticated;
GRANT ALL ON public.payments TO authenticated;
GRANT ALL ON public.abstracts TO authenticated;
GRANT ALL ON public.admins TO authenticated;
GRANT ALL ON public.activity_logs TO authenticated;
GRANT ALL ON public.email_notifications TO authenticated;
GRANT SELECT ON public.settings TO authenticated;

-- Grant access to views
GRANT SELECT ON public.paper_submissions_view TO authenticated;
GRANT SELECT ON public.payment_summary_view TO authenticated;

-- Grant execute on functions
GRANT EXECUTE ON FUNCTION get_user_statistics() TO authenticated;
GRANT EXECUTE ON FUNCTION get_paper_statistics() TO authenticated;
GRANT EXECUTE ON FUNCTION log_activity(UUID, UUID, VARCHAR, VARCHAR, UUID, TEXT) TO authenticated;
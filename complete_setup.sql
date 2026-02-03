-- =============================================
-- SITE-EMAR 2026 COMPLETE DATABASE SETUP
-- Run this script in Supabase SQL Editor
-- =============================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =============================================
-- 1. DROP EXISTING TABLES (CLEAN SLATE)
-- =============================================

DROP TABLE IF EXISTS public.activity_logs CASCADE;
DROP TABLE IF EXISTS public.email_notifications CASCADE;
DROP TABLE IF EXISTS public.abstracts CASCADE;
DROP TABLE IF EXISTS public.payments CASCADE;
DROP TABLE IF EXISTS public.papers CASCADE;
DROP TABLE IF EXISTS public.users CASCADE;
DROP TABLE IF EXISTS public.admins CASCADE;
DROP TABLE IF EXISTS public.settings CASCADE;
DROP TABLE IF EXISTS public.conference_settings CASCADE;

-- =============================================
-- 2. CREATE TABLES
-- =============================================

-- Conference Settings Table
CREATE TABLE IF NOT EXISTS public.conference_settings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    setting_key VARCHAR(100) UNIQUE NOT NULL,
    setting_value TEXT NOT NULL,
    setting_type VARCHAR(50) DEFAULT 'string' CHECK (setting_type IN ('string', 'number', 'boolean', 'json')),
    description TEXT,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Users Table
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

-- Admins Table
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

-- Papers Table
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

-- Payments Table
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

-- Abstracts Table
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

-- Activity Logs Table
CREATE TABLE IF NOT EXISTS public.activity_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    -- Who performed the action
    user_id UUID REFERENCES public.users(id) ON DELETE SET NULL,
    admin_id UUID REFERENCES public.admins(id) ON DELETE SET NULL,
    user_email VARCHAR(255),
    
    -- What action was performed
    action VARCHAR(100) NOT NULL,
    entity_type VARCHAR(50) NOT NULL,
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

-- Email Notifications Table
CREATE TABLE IF NOT EXISTS public.email_notifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    recipient_email VARCHAR(255) NOT NULL,
    recipient_name VARCHAR(255),
    
    email_type VARCHAR(100) NOT NULL,
    subject VARCHAR(500) NOT NULL,
    body TEXT NOT NULL,
    
    status VARCHAR(50) DEFAULT 'pending' CHECK (status IN ('pending', 'sent', 'failed')),
    sent_at TIMESTAMP WITH TIME ZONE,
    error_message TEXT,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =============================================
-- 3. CREATE INDEXES
-- =============================================

CREATE INDEX idx_users_email ON public.users(email);
CREATE INDEX idx_users_auth_id ON public.users(auth_id);
CREATE INDEX idx_users_category ON public.users(category);
CREATE INDEX idx_users_payment ON public.users(payment_completed);

CREATE INDEX idx_papers_user_id ON public.papers(user_id);
CREATE INDEX idx_papers_status ON public.papers(status);
CREATE INDEX idx_papers_submission_date ON public.papers(submission_date DESC);

CREATE INDEX idx_payments_user_id ON public.payments(user_id);
CREATE INDEX idx_payments_status ON public.payments(status);
CREATE INDEX idx_payments_razorpay ON public.payments(razorpay_payment_id);

CREATE INDEX idx_activity_logs_user ON public.activity_logs(user_id);
CREATE INDEX idx_activity_logs_created ON public.activity_logs(created_at DESC);

-- =============================================
-- 4. CREATE TRIGGERS
-- =============================================

-- Function to update 'updated_at' timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Apply triggers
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

-- =============================================
-- 5. INSERT DEFAULT DATA
-- =============================================

-- Insert conference settings
INSERT INTO public.conference_settings (setting_key, setting_value, setting_type, description) VALUES
    ('registration_open', 'true', 'boolean', 'Whether registration is currently open'),
    ('submission_deadline', '2026-03-31T23:59:59Z', 'string', 'Paper submission deadline'),
    ('conference_name', 'SITE-EMAR 2026', 'string', 'Conference name'),
    ('admin_email', 'convener.siteemar2026@sasi.ac.in', 'string', 'Admin email for notifications')
ON CONFLICT (setting_key) DO NOTHING;

-- =============================================
-- 6. ROW LEVEL SECURITY (RLS) POLICIES
-- =============================================

-- Enable RLS on all tables
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.admins ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.papers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.abstracts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.activity_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.email_notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.conference_settings ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if any
DROP POLICY IF EXISTS "Allow anonymous registration" ON public.users;
DROP POLICY IF EXISTS "Users can view own data" ON public.users;
DROP POLICY IF EXISTS "Users can update own data" ON public.users;
DROP POLICY IF EXISTS "Admins can view all users" ON public.users;
DROP POLICY IF EXISTS "Admins can update all users" ON public.users;

DROP POLICY IF EXISTS "Users can insert own papers" ON public.papers;
DROP POLICY IF EXISTS "Users can view own papers" ON public.papers;
DROP POLICY IF EXISTS "Users can update own papers" ON public.papers;
DROP POLICY IF EXISTS "Admins can view all papers" ON public.papers;
DROP POLICY IF EXISTS "Admins can update all papers" ON public.papers;

DROP POLICY IF EXISTS "Users can insert own payments" ON public.payments;
DROP POLICY IF EXISTS "Users can view own payments" ON public.payments;
DROP POLICY IF EXISTS "Admins can view all payments" ON public.payments;
DROP POLICY IF EXISTS "Admins can update all payments" ON public.payments;

DROP POLICY IF EXISTS "Anyone can read settings" ON public.conference_settings;
DROP POLICY IF EXISTS "Admins can update settings" ON public.conference_settings;

-- USERS TABLE POLICIES
-- Allow anonymous users to insert during registration
CREATE POLICY "Allow anonymous registration" ON public.users
    FOR INSERT
    TO anon
    WITH CHECK (true);

-- Allow authenticated users to view their own data
CREATE POLICY "Users can view own data" ON public.users
    FOR SELECT
    TO authenticated
    USING (auth_id = auth.uid());

-- Allow authenticated users to update their own data
CREATE POLICY "Users can update own data" ON public.users
    FOR UPDATE
    TO authenticated
    USING (auth_id = auth.uid())
    WITH CHECK (auth_id = auth.uid());

-- Allow admins to view all users
CREATE POLICY "Admins can view all users" ON public.users
    FOR SELECT
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.admins
            WHERE admins.auth_id = auth.uid()
            AND admins.is_active = true
        )
    );

-- Allow admins to update all users
CREATE POLICY "Admins can update all users" ON public.users
    FOR UPDATE
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.admins
            WHERE admins.auth_id = auth.uid()
            AND admins.is_active = true
        )
    );

-- PAPERS TABLE POLICIES
CREATE POLICY "Users can insert own papers" ON public.papers
    FOR INSERT
    TO authenticated
    WITH CHECK (
        user_id IN (
            SELECT id FROM public.users WHERE auth_id = auth.uid()
        )
    );

CREATE POLICY "Users can view own papers" ON public.papers
    FOR SELECT
    TO authenticated
    USING (
        user_id IN (
            SELECT id FROM public.users WHERE auth_id = auth.uid()
        )
    );

CREATE POLICY "Users can update own papers" ON public.papers
    FOR UPDATE
    TO authenticated
    USING (
        user_id IN (
            SELECT id FROM public.users WHERE auth_id = auth.uid()
        )
    );

CREATE POLICY "Admins can view all papers" ON public.papers
    FOR SELECT
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.admins
            WHERE admins.auth_id = auth.uid()
            AND admins.is_active = true
        )
    );

CREATE POLICY "Admins can update all papers" ON public.papers
    FOR UPDATE
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.admins
            WHERE admins.auth_id = auth.uid()
            AND admins.is_active = true
        )
    );

-- PAYMENTS TABLE POLICIES
CREATE POLICY "Users can insert own payments" ON public.payments
    FOR INSERT
    TO authenticated
    WITH CHECK (
        user_id IN (
            SELECT id FROM public.users WHERE auth_id = auth.uid()
        )
    );

CREATE POLICY "Users can view own payments" ON public.payments
    FOR SELECT
    TO authenticated
    USING (
        user_id IN (
            SELECT id FROM public.users WHERE auth_id = auth.uid()
        )
    );

CREATE POLICY "Admins can view all payments" ON public.payments
    FOR SELECT
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.admins
            WHERE admins.auth_id = auth.uid()
            AND admins.is_active = true
        )
    );

CREATE POLICY "Admins can update all payments" ON public.payments
    FOR UPDATE
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.admins
            WHERE admins.auth_id = auth.uid()
            AND admins.is_active = true
        )
    );

-- CONFERENCE SETTINGS POLICIES
CREATE POLICY "Anyone can read settings" ON public.conference_settings
    FOR SELECT
    TO anon, authenticated
    USING (true);

CREATE POLICY "Admins can update settings" ON public.conference_settings
    FOR ALL
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.admins
            WHERE admins.auth_id = auth.uid()
            AND admins.is_active = true
        )
    );

-- ADMINS TABLE POLICIES
CREATE POLICY "Admins can view all admins" ON public.admins
    FOR SELECT
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.admins
            WHERE admins.auth_id = auth.uid()
            AND admins.is_active = true
        )
    );

-- ACTIVITY LOGS POLICIES
CREATE POLICY "Admins can view all logs" ON public.activity_logs
    FOR SELECT
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.admins
            WHERE admins.auth_id = auth.uid()
            AND admins.is_active = true
        )
    );

CREATE POLICY "Anyone can insert logs" ON public.activity_logs
    FOR INSERT
    TO anon, authenticated
    WITH CHECK (true);

-- EMAIL NOTIFICATIONS POLICIES
CREATE POLICY "Anyone can insert notifications" ON public.email_notifications
    FOR INSERT
    TO anon, authenticated
    WITH CHECK (true);

CREATE POLICY "Admins can view all notifications" ON public.email_notifications
    FOR SELECT
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.admins
            WHERE admins.auth_id = auth.uid()
            AND admins.is_active = true
        )
    );

-- ABSTRACTS TABLE POLICIES
CREATE POLICY "Users can insert own abstracts" ON public.abstracts
    FOR INSERT
    TO authenticated
    WITH CHECK (
        user_id IN (
            SELECT id FROM public.users WHERE auth_id = auth.uid()
        )
    );

CREATE POLICY "Users can view own abstracts" ON public.abstracts
    FOR SELECT
    TO authenticated
    USING (
        user_id IN (
            SELECT id FROM public.users WHERE auth_id = auth.uid()
        )
    );

CREATE POLICY "Admins can view all abstracts" ON public.abstracts
    FOR SELECT
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.admins
            WHERE admins.auth_id = auth.uid()
            AND admins.is_active = true
        )
    );

-- =============================================
-- 7. GRANT PERMISSIONS
-- =============================================

GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT ALL ON ALL TABLES IN SCHEMA public TO authenticated;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO anon;
GRANT INSERT ON public.users TO anon;
GRANT INSERT ON public.email_notifications TO anon;
GRANT INSERT ON public.activity_logs TO anon;

-- =============================================
-- SETUP COMPLETE
-- =============================================

-- Verify setup
SELECT 'Setup completed successfully!' as message;
SELECT 'Total tables created: ' || count(*)::text as tables_count
FROM information_schema.tables 
WHERE table_schema = 'public' 
AND table_type = 'BASE TABLE';

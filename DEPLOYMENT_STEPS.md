# 🚀 SITE-EMAR 2026 - Complete Deployment Guide

## Prerequisites
- Supabase account created
- Project created at: https://dcxxtdkpsnywoulcbwba.supabase.co
- Code downloaded to your computer

---

## 📋 STEP-BY-STEP DEPLOYMENT

### STEP 1: Deploy Database Schema (5 minutes)

#### 1.1 Open SQL Editor
Go to: **https://app.supabase.com/project/dcxxtdkpsnywoulcbwba/sql/new**

#### 1.2 Run schema.sql
1. Open file `supabase/schema.sql` from your project folder
2. **Select ALL** (Ctrl+A)
3. **Copy** (Ctrl+C)
4. Paste into Supabase SQL editor
5. Click **RUN** button
6. ✅ Wait for "Success. No rows returned"

**Result:** Creates 8 database tables (users, admins, papers, payments, etc.)

---

#### 1.3 Run rls.sql
1. Click **"New query"** button in Supabase
2. Open file `supabase/rls.sql`
3. **Select ALL** (Ctrl+A), **Copy** (Ctrl+C)
4. Paste into SQL editor
5. Click **RUN**
6. ✅ Wait for "Success"

**Result:** Creates security policies for all tables

---

#### 1.4 Run storage.sql
1. Click **"New query"** button
2. Open file `supabase/storage.sql`
3. Copy ALL, Paste, Click **RUN**
4. ✅ Wait for "Success"

**Result:** Creates 3 storage buckets (papers, payment-proofs, templates)

---

#### 1.5 Run seed.sql
1. Click **"New query"** button
2. Open file `supabase/seed.sql`
3. Copy ALL, Paste, Click **RUN**
4. ✅ Wait for "Success"

**Result:** Creates email templates and initial settings

---

### STEP 2: Create Admin Account (3 minutes)

#### 2.1 Create Auth User
1. Go to: **https://app.supabase.com/project/dcxxtdkpsnywoulcbwba/auth/users**
2. Click **"Add user"** → **"Create new user"**
3. Fill in:
   ```
   Email: convener.siteemar2026@sasi.ac.in
   Password: [YOUR-STRONG-PASSWORD]
   Auto Confirm Email: ✅ CHECK THIS BOX
   ```
4. Click **"Create user"**
5. **COPY the UUID** from the user list (looks like: `1437a426-740d-44c8-b008-333f02e2f1d5`)

---

#### 2.2 Link Admin to Database
1. Go back to SQL Editor: **https://app.supabase.com/project/dcxxtdkpsnywoulcbwba/sql/new**
2. Click **"New query"**
3. Paste this SQL (replace the UUID with yours):

```sql
INSERT INTO public.admins (
    auth_id,
    email,
    full_name,
    role,
    is_active
) VALUES (
    'PASTE-YOUR-UUID-HERE',  -- Replace this!
    'convener.siteemar2026@sasi.ac.in',
    'SITE-EMAR Admin',
    'super_admin',
    true
);
```

4. Click **RUN**
5. ✅ Should see "Success. 1 row inserted"

---

### STEP 3: Verify Setup (2 minutes)

#### 3.1 Check Database Tables
1. Go to: **Table Editor** in Supabase sidebar
2. Verify these tables exist:
   - ✅ users
   - ✅ admins
   - ✅ papers
   - ✅ payments
   - ✅ email_notifications
   - ✅ conference_settings
   - ✅ paper_categories
   - ✅ paper_tracks

---

#### 3.2 Check Storage Buckets
1. Go to: **Storage** in Supabase sidebar
2. Verify these buckets exist:
   - ✅ papers (private)
   - ✅ payment-proofs (private)
   - ✅ templates (public)

---

#### 3.3 Check Admin Record
Run this query in SQL editor:
```sql
SELECT * FROM public.admins WHERE email = 'convener.siteemar2026@sasi.ac.in';
```

Should show:
- ✅ auth_id: (your UUID)
- ✅ email: convener.siteemar2026@sasi.ac.in
- ✅ role: super_admin
- ✅ is_active: true

---

### STEP 4: Test Connection (1 minute)

#### 4.1 Open Website
1. Open `registration.html` in your web browser
2. Press **F12** to open Developer Console
3. Type: `testConnection()`
4. Press **Enter**

**Expected Result:**
```
✅ Supabase connected successfully!
```

---

### STEP 5: Test Admin Login (1 minute)

1. Open `login.html` in browser
2. Enter:
   - **Email:** `convener.siteemar2026@sasi.ac.in`
   - **Password:** (the password you created in Step 2.1)
3. Click **"Login"**

**Expected Result:**
- ✅ Redirects to `admin.html`
- ✅ Shows admin dashboard with statistics (all zeros)

---

## 🎉 SUCCESS! What's Working Now:

### ✅ Backend Services
- Database with 8 tables
- Row Level Security active
- Storage buckets ready
- Email notification system configured

### ✅ Authentication
- Admin account: `convener.siteemar2026@sasi.ac.in`
- Real Supabase Auth (no fake localStorage)
- Auto-redirect based on user type

### ✅ Admin Capabilities
- View all paper submissions
- Accept/Reject papers with comments
- Dashboard with statistics
- All actions logged with timestamps

### ✅ User Features
- User registration
- Paper submission with PDF upload
- Payment integration ready (needs Razorpay key)
- Email notifications (queued to admin email)

---

## 📧 Email Configuration (Optional)

All admin notifications go to: **convener.siteemar2026@sasi.ac.in**

Emails are currently **queued** in the `email_notifications` table but not sent.

**To send emails automatically:**
1. Set up SendGrid/Mailgun/AWS SES account
2. Store API keys in Supabase secrets
3. Create Edge Function to process email queue
4. OR set up external cron job to check queue

**For now:** Check `email_notifications` table to see pending emails.

---

## 💳 Payment Configuration (Optional)

**To enable Razorpay payments:**

1. Go to: https://dashboard.razorpay.com (create account if needed)
2. Get your **Test Key ID** (starts with `rzp_test_`)
3. Open `js/registration.js` in your code editor
4. Find line ~115: `key: 'YOUR_RAZORPAY_KEY_ID'`
5. Replace with: `key: 'rzp_test_YOUR_ACTUAL_KEY'`
6. Save file

**Test card for Razorpay:**
- Card: `4111 1111 1111 1111`
- CVV: Any 3 digits
- Expiry: Any future date

---

## 🧪 Testing Workflow

### Test 1: User Registration
1. Open `registration.html`
2. Fill form (choose "Listener" for lowest fee)
3. Submit
4. Check Supabase → Table Editor → users (record appears)

### Test 2: Paper Submission
1. First create a test user in Supabase Auth
2. Login at `login.html` with test user
3. Go to `papersubmission.html`
4. Upload a PDF paper
5. Check Storage → papers bucket (file uploaded)
6. Check Table Editor → papers (record created)

### Test 3: Admin Review
1. Login as admin
2. Go to `admin.html`
3. See submitted paper
4. Click Accept/Reject
5. Add comment
6. Check email_notifications table (email queued)

---

## 🔧 Troubleshooting

### Connection Failed
- Check Supabase project is not paused
- Verify URL and keys in `js/supabaseClient.js`
- Check internet connection

### Login Not Working
- Verify admin UUID in admins table matches auth user ID
- Check password is correct
- Look at browser console for error messages

### File Upload Failing
- Verify storage buckets exist
- Check RLS policies allow uploads
- Ensure file is < 10MB for papers

---

## 🎯 Production Checklist

Before going live:

- [ ] Change admin password to strong password
- [ ] Set up real email sending (SendGrid/SES)
- [ ] Add Razorpay production keys
- [ ] Test all user flows end-to-end
- [ ] Set up database backups
- [ ] Configure custom domain (optional)
- [ ] Delete debug files (debug-login.html, etc.)

---

## 📞 Support

**Database URL:** https://dcxxtdkpsnywoulcbwba.supabase.co  
**Admin Email:** convener.siteemar2026@sasi.ac.in

**Project Files:**
- Frontend: All HTML files in root folder
- Backend: All JS files in `js/` folder
- Database: All SQL files in `supabase/` folder

---

## ✅ Quick Reference

**Admin Login:**
- URL: `login.html`
- Email: `convener.siteemar2026@sasi.ac.in`
- Password: (set in Step 2.1)

**Supabase Dashboard:**
- Project: https://app.supabase.com/project/dcxxtdkpsnywoulcbwba
- SQL Editor: Add `/sql/new` to URL
- Table Editor: Add `/editor` to URL
- Auth Users: Add `/auth/users` to URL
- Storage: Add `/storage/buckets` to URL

---

**Last Updated:** 2026-02-01  
**Version:** 1.0 - Production Ready

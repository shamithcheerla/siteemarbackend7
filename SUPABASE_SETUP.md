# Supabase Setup Guide for SITE-EMAR 2026

## Prerequisites

- Access to your Supabase project dashboard
- Project URL: `https://cikaeialdcyxniwxtmzl.supabase.co`
- Anon Key configured in `supabaseClient.js`

## Step 1: Configure Authentication Settings

1. Go to **Authentication** → **Settings** in your Supabase dashboard
2. Under **Email Auth**, configure:
   - ✅ Enable Email provider
   - ⚠️ **IMPORTANT**: Disable "Confirm email" (or set to false)
     - This allows users to register without email verification
     - You can enable this later for production
3. Under **Auth Providers**, ensure Email is enabled
4. Click **Save**

## Step 2: Run Database Setup Script

1. Navigate to **SQL Editor** in your Supabase dashboard
2. Click **New Query**
3. Copy the entire contents of `complete_setup.sql`
4. Paste into the SQL editor
5. Click **Run** or press `Ctrl+Enter`
6. Wait for completion (should take 5-10 seconds)
7. Verify you see: "Setup completed successfully!"

### What This Script Does

- Creates all necessary tables (users, papers, payments, etc.)
- Sets up Row Level Security (RLS) policies
- Configures indexes for performance
- Adds triggers for auto-updating timestamps
- Grants proper permissions for anonymous registration

## Step 3: Create Admin Account (Optional)

To access the admin panel, you need to create an admin account:

1. Go to **SQL Editor**
2. Run this query (replace with your email):

```sql
-- First, create the auth user manually in Authentication > Users
-- Then run this to make them an admin:

INSERT INTO public.admins (auth_id, email, full_name, role)
SELECT 
    id,
    'convener.siteemar2026@sasi.ac.in',
    'Conference Convener',
    'super_admin'
FROM auth.users
WHERE email = 'convener.siteemar2026@sasi.ac.in'
ON CONFLICT (email) DO NOTHING;
```

## Step 4: Test the Setup

### Test Database Connection

1. Open your website in a browser
2. Open browser console (F12)
3. Run: `testConnection()`
4. You should see: "✅ Supabase connected successfully!"

### Test Registration

1. Navigate to the registration page
2. Fill out the form with test data
3. Submit the form
4. Check browser console for any errors
5. Verify in Supabase:
   - Go to **Table Editor** → **users**
   - You should see your new registration

## Step 5: Configure Storage (For File Uploads)

If you plan to accept paper submissions:

1. Go to **Storage** in Supabase dashboard
2. Click **Create a new bucket**
3. Name it: `papers`
4. Set as **Public** or **Private** based on your needs
5. Configure RLS policies for the bucket

### Storage RLS Policy Example

```sql
-- Allow authenticated users to upload papers
CREATE POLICY "Users can upload papers"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (bucket_id = 'papers');

-- Allow users to read their own papers
CREATE POLICY "Users can read own papers"
ON storage.objects FOR SELECT
TO authenticated
USING (bucket_id = 'papers' AND auth.uid()::text = (storage.foldername(name))[1]);
```

## Troubleshooting

### Issue: "new row violates row-level security policy"

**Solution**: Make sure you ran the `complete_setup.sql` script completely. The RLS policies should allow anonymous registration.

### Issue: "relation 'public.users' does not exist"

**Solution**: The database tables weren't created. Re-run the `complete_setup.sql` script.

### Issue: "duplicate key value violates unique constraint"

**Solution**: You're trying to register with an email that already exists. Use a different email or delete the existing user from the database.

### Issue: Email confirmation required

**Solution**: 
1. Go to **Authentication** → **Settings**
2. Find "Confirm email" setting
3. Disable it for testing
4. Re-enable for production

### Issue: Cannot connect to Supabase

**Solution**:
1. Verify your `SUPABASE_URL` and `SUPABASE_ANON_KEY` in `supabaseClient.js`
2. Check that the Supabase CDN script is loaded in your HTML:
   ```html
   <script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2"></script>
   ```

## Verification Checklist

- [ ] Authentication settings configured
- [ ] `complete_setup.sql` executed successfully
- [ ] Admin account created (if needed)
- [ ] Test connection successful
- [ ] Test registration successful
- [ ] User data appears in Supabase dashboard
- [ ] Storage bucket created (if using file uploads)

## Next Steps

1. Test the complete registration flow
2. Test login functionality
3. Test paper submission (if applicable)
4. Configure email templates in Supabase
5. Set up production environment variables
6. Enable email confirmation for production

## Support

If you encounter issues:
1. Check browser console for errors
2. Check Supabase logs in dashboard
3. Verify all SQL scripts ran successfully
4. Ensure RLS policies are enabled

## Security Notes

⚠️ **Important for Production**:
- Enable email confirmation
- Use environment variables for sensitive keys
- Never commit API keys to version control
- Regularly review RLS policies
- Enable rate limiting in Supabase settings

-- BOB MEDIA Phase 2 Supabase Migration (6 Required Tables + Indexes + RLS)
-- Run inside Supabase SQL Editor (Project region: Mumbai / ap-south-1 if available)

CREATE SEQUENCE IF NOT EXISTS public.enquiry_seq START 1;

-- 1. admin_profiles (Single Super Admin)
CREATE TABLE IF NOT EXISTS public.admin_profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  role TEXT NOT NULL DEFAULT 'super_admin' CHECK (role = 'super_admin'),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 2. enquiries
CREATE TABLE IF NOT EXISTS public.enquiries (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  enquiry_code TEXT NOT NULL UNIQUE DEFAULT (
    'BOB-' || to_char(now(), 'YYYY') || '-' || lpad(nextval('public.enquiry_seq')::text, 5, '0')
  ),
  customer_name TEXT NOT NULL CHECK (char_length(customer_name) BETWEEN 2 AND 100),
  mobile TEXT NOT NULL CHECK (mobile ~ '^[0-9+\-\s]{10,15}$'),
  email TEXT NOT NULL CHECK (email ~* '^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$'),
  company TEXT,
  service TEXT NOT NULL CHECK (service IN ('Graphic Designing', 'Printing', 'Event Management', 'Digital Marketing')),
  budget TEXT,
  delivery_date DATE,
  message TEXT NOT NULL CHECK (char_length(message) BETWEEN 5 AND 2000),
  status TEXT NOT NULL DEFAULT 'New' CHECK (status IN ('New','Follow-up','Quotation Sent','Confirmed','In Progress','Completed','Lost')),
  is_demo BOOLEAN NOT NULL DEFAULT false,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 3. enquiry_remarks (Internal admin notes)
CREATE TABLE IF NOT EXISTS public.enquiry_remarks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  enquiry_id UUID NOT NULL REFERENCES public.enquiries(id) ON DELETE CASCADE,
  author_id UUID REFERENCES public.admin_profiles(id) ON DELETE SET NULL,
  remark TEXT NOT NULL CHECK (char_length(remark) > 0),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 4. enquiry_status_history (Audit trail)
CREATE TABLE IF NOT EXISTS public.enquiry_status_history (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  enquiry_id UUID NOT NULL REFERENCES public.enquiries(id) ON DELETE CASCADE,
  old_status TEXT,
  new_status TEXT NOT NULL,
  changed_by UUID REFERENCES public.admin_profiles(id) ON DELETE SET NULL,
  changed_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 5. portfolio_items (Synced with portfolio-images Storage bucket)
CREATE TABLE IF NOT EXISTS public.portfolio_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  category TEXT NOT NULL CHECK (category IN ('Designing', 'Printing', 'Event Management', 'Digital Marketing')),
  description TEXT,
  image_url TEXT,
  storage_path TEXT,
  is_active BOOLEAN NOT NULL DEFAULT true,
  is_demo BOOLEAN NOT NULL DEFAULT false,
  display_order INT NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 6. notification_logs (Resend email tracking & retry queue)
CREATE TABLE IF NOT EXISTS public.notification_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  enquiry_id UUID REFERENCES public.enquiries(id) ON DELETE SET NULL,
  email_type TEXT NOT NULL CHECK (email_type IN ('admin_notification','customer_acknowledgement')),
  recipient_email TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('pending','sent','failed')),
  attempts INT NOT NULL DEFAULT 0,
  error_message TEXT,
  provider_message_id TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_enquiries_status ON public.enquiries(status);
CREATE INDEX IF NOT EXISTS idx_enquiries_created_at ON public.enquiries(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_enquiries_service ON public.enquiries(service);
CREATE INDEX IF NOT EXISTS idx_portfolio_active_cat ON public.portfolio_items(is_active, category);
CREATE INDEX IF NOT EXISTS idx_notification_logs_status ON public.notification_logs(status);

-- Helper: Is authenticated user the configured admin?
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN LANGUAGE sql STABLE SECURITY DEFINER AS $$
  SELECT EXISTS (SELECT 1 FROM public.admin_profiles WHERE id = auth.uid());
$$;

-- Enable Row Level Security (RLS)
ALTER TABLE public.admin_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.enquiries ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.enquiry_remarks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.enquiry_status_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.portfolio_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notification_logs ENABLE ROW LEVEL SECURITY;

-- Policies
CREATE POLICY "admin_profiles_select_own" ON public.admin_profiles FOR SELECT USING (auth.uid() = id);
CREATE POLICY "enquiries_public_insert" ON public.enquiries FOR INSERT TO anon, authenticated WITH CHECK (true);
CREATE POLICY "enquiries_admin_all" ON public.enquiries FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "remarks_admin_all" ON public.enquiry_remarks FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "history_admin_all" ON public.enquiry_status_history FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "portfolio_public_read_active" ON public.portfolio_items FOR SELECT TO anon, authenticated USING (is_active = true OR public.is_admin());
CREATE POLICY "portfolio_admin_write" ON public.portfolio_items FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "logs_admin_all" ON public.notification_logs FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());

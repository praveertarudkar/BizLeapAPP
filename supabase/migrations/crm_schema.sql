-- CRM Schema for BizLeap

-- 1. Contacts Table
CREATE TABLE IF NOT EXISTS public.crm_contacts (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
    name TEXT NOT NULL,
    company TEXT,
    email TEXT,
    phone TEXT,
    status TEXT DEFAULT 'New', -- New, Contacted, Qualified, Lost
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable RLS for Contacts
ALTER TABLE public.crm_contacts ENABLE ROW LEVEL SECURITY;

-- Policies for Contacts
CREATE POLICY "Users can view their own contacts" ON public.crm_contacts
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own contacts" ON public.crm_contacts
    FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own contacts" ON public.crm_contacts
    FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own contacts" ON public.crm_contacts
    FOR DELETE USING (auth.uid() = user_id);

-- 2. Deals Table (Pipeline)
CREATE TABLE IF NOT EXISTS public.crm_deals (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
    contact_id UUID REFERENCES public.crm_contacts(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    value NUMERIC DEFAULT 0,
    stage TEXT DEFAULT 'Lead', -- Lead, Pitch, Negotiation, Won, Lost
    expected_close_date DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable RLS for Deals
ALTER TABLE public.crm_deals ENABLE ROW LEVEL SECURITY;

-- Policies for Deals
CREATE POLICY "Users can view their own deals" ON public.crm_deals
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own deals" ON public.crm_deals
    FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own deals" ON public.crm_deals
    FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own deals" ON public.crm_deals
    FOR DELETE USING (auth.uid() = user_id);

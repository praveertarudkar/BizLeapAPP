-- FULL BACKEND SCHEMA FOR BIZLEAP

-- 1. Users Profiles
CREATE TABLE IF NOT EXISTS public.users_profiles (
    id UUID REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
    full_name TEXT,
    company_name TEXT,
    role TEXT DEFAULT 'Employee', -- Admin, Manager, Employee
    tier TEXT DEFAULT 'Free', -- Free, Premium, Enterprise
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.users_profiles ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view and edit own profile" ON public.users_profiles
    FOR ALL USING (auth.uid() = id);

-- 2. CRM Deals (Pipeline)
CREATE TABLE IF NOT EXISTS public.crm_deals (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
    contact_id UUID REFERENCES public.crm_contacts(id) ON DELETE SET NULL,
    deal_name TEXT NOT NULL,
    value NUMERIC DEFAULT 0,
    stage TEXT DEFAULT 'Lead', -- Lead, Negotiation, Won, Lost
    expected_close_date DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.crm_deals ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can manage own deals" ON public.crm_deals
    FOR ALL USING (auth.uid() = user_id);

-- 3. Websites (Site Builder)
CREATE TABLE IF NOT EXISTS public.websites (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
    business_name TEXT NOT NULL,
    domain TEXT UNIQUE,
    html_content TEXT,
    status TEXT DEFAULT 'Draft', -- Draft, Published
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.websites ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can manage own websites" ON public.websites
    FOR ALL USING (auth.uid() = user_id);

-- 4. Chatbots (Agent Factory)
CREATE TABLE IF NOT EXISTS public.chatbots (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
    bot_name TEXT NOT NULL,
    persona TEXT NOT NULL,
    status TEXT DEFAULT 'Online',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.chatbots ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can manage own chatbots" ON public.chatbots
    FOR ALL USING (auth.uid() = user_id);

-- 5. Social Queue
CREATE TABLE IF NOT EXISTS public.social_queue (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
    content TEXT NOT NULL,
    platforms TEXT[] NOT NULL, -- e.g., ['LinkedIn', 'Twitter']
    status TEXT DEFAULT 'Scheduled', -- Scheduled, Published, Failed
    scheduled_at TIMESTAMP WITH TIME ZONE NOT NULL,
    published_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.social_queue ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can manage own social queue" ON public.social_queue
    FOR ALL USING (auth.uid() = user_id);

-- 6. AI Assets
CREATE TABLE IF NOT EXISTS public.ai_assets (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
    asset_type TEXT NOT NULL, -- 'Image', 'Video', 'Copy'
    prompt TEXT,
    asset_url TEXT,
    metadata JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.ai_assets ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can manage own assets" ON public.ai_assets
    FOR ALL USING (auth.uid() = user_id);

-- 7. Set up Storage Bucket for Assets
-- Note: Run this or create bucket manually in Supabase Dashboard -> Storage -> Create Bucket named 'assets'
INSERT INTO storage.buckets (id, name, public) VALUES ('assets', 'assets', true)
ON CONFLICT (id) DO NOTHING;

CREATE POLICY "Users can upload assets" ON storage.objects
    FOR INSERT WITH CHECK (bucket_id = 'assets' AND auth.uid() = owner);

CREATE POLICY "Anyone can view assets" ON storage.objects
    FOR SELECT USING (bucket_id = 'assets');

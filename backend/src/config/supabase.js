const { createClient } = require('@supabase/supabase-js');
const dns = require('dns');

// FORCE GOOGLE DNS TO BYPASS ISP BLOCKS
// This affects the internal Node.js DNS resolution
try {
  dns.setServers(['8.8.8.8', '8.8.4.4', '1.1.1.1']);
  console.log('[Backend] Global DNS resolution set to Google/Cloudflare');
} catch (e) {
  console.error('[Backend] DNS Config Error:', e.message);
}

const supabaseUrl = process.env.SUPABASE_URL;
const supabaseServiceRoleKey = process.env.SUPABASE_SERVICE_ROLE_KEY;

if (!supabaseUrl || !supabaseServiceRoleKey) {
  console.error('[Backend] CRITICAL ERROR: Missing Supabase environment variables in .env');
  process.exit(1);
}

// Create Supabase Client with global access (Service Role)
const supabase = createClient(supabaseUrl, supabaseServiceRoleKey, {
  auth: {
    autoRefreshToken: false,
    persistSession: false
  }
});

// Verify Connection and Schema on Startup
const verifyConnection = async () => {
  try {
    const { data, error } = await supabase.from('users').select('count', { count: 'exact', head: true });
    if (error) {
      if (error.code === '42P01') {
        console.warn('[Backend] WARNING: "users" table not found in Supabase. Please run the SQL migration.');
      } else {
        console.error('[Backend] Supabase Connection Error:', error.message);
      }
    } else {
      console.log('[Backend] Supabase Connected Successfully.');
    }
  } catch (e) {
    console.error('[Backend] Fatal Connection Error:', e.message);
  }
};

verifyConnection();

module.exports = supabase;

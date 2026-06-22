const jwt = require('jsonwebtoken');
const supabase = require('../config/supabase');
const { v4: uuidv4 } = require('uuid');

const generateToken = (id) => {
  return jwt.sign({ id }, process.env.JWT_SECRET, {
    expiresIn: process.env.JWT_EXPIRES_IN
  });
};

exports.register = async (req, res) => {
  const { email, password, fullName } = req.body;
  console.log(`[Backend] Attempting registration for: ${email}`);

  try {
    const { data: authData, error: authError } = await supabase.auth.signUp({
      email,
      password,
      options: {
        data: { full_name: fullName }
      }
    });

    if (authError) {
      console.error(`[Backend] Supabase Auth Error: ${authError.message}`);
      throw authError;
    }

    // Create user in our public.users table
    const { data: userData, error: userError } = await supabase
      .from('users')
      .insert([
        {
          id: authData.user.id,
          email,
          full_name: fullName,
          login_provider: 'email'
        }
      ])
      .select()
      .single();

    if (userError) {
      console.error(`[Backend] Database User Sync Error: ${userError.message}`);
      throw userError;
    }

    console.log(`[Backend] Registration Success: ${userData.id}`);
    res.status(201).json({
      success: true,
      token: generateToken(userData.id),
      user: userData
    });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
};

exports.login = async (req, res) => {
  const { email, password } = req.body;
  console.log(`[Backend] Attempting login for: ${email}`);

  try {
    const { data: authData, error: authError } = await supabase.auth.signInWithPassword({
      email,
      password
    });

    if (authError) {
      console.error(`[Backend] Supabase Auth Error: ${authError.message}`);
      throw authError;
    }

    const { data: user, error: userError } = await supabase
      .from('users')
      .select('*')
      .eq('id', authData.user.id)
      .single();

    if (userError) {
      console.error(`[Backend] Database User Sync Error: ${userError.message}`);
      throw userError;
    }

    console.log(`[Backend] Login Success: ${user.id}`);
    res.status(200).json({
      success: true,
      token: generateToken(user.id),
      user
    });
  } catch (error) {
    res.status(401).json({ success: false, message: error.message });
  }
};

exports.googleLogin = async (req, res) => {
  const { idToken, accessToken } = req.body;

  if (!idToken) {
    console.error('[Backend] Google Login Error: Missing ID Token');
    return res.status(400).json({ success: false, message: 'ID Token is required' });
  }

  console.log(`[Backend] Processing Google Login Exchange for ID Token: ${idToken.substring(0, 15)}...`);

  try {
    // Exchange Google Token for Supabase Session
    const options = {
      provider: 'google',
      token: idToken,
    };

    if (accessToken) {
      options.access_token = accessToken;
    }

    const { data: authData, error: authError } = await supabase.auth.signInWithIdToken(options);

    if (authError) {
      console.error(`[Backend] Supabase Auth Error: ${authError.status} - ${authError.message}`);
      return res.status(401).json({ success: false, message: `Google Auth Failed: ${authError.message}` });
    }

    // Sync with our public.users table
    console.log(`[Backend] Syncing Google user to database: ${authData.user.id}`);

    const metadata = authData.user.user_metadata || {};
    const { data: user, error: userError } = await supabase
      .from('users')
      .upsert({
        id: authData.user.id,
        email: authData.user.email,
        full_name: metadata.full_name || metadata.name || authData.user.email.split('@')[0],
        avatar_url: metadata.avatar_url || metadata.picture,
        login_provider: 'google',
        last_login: new Date().toISOString(),
      })
      .select()
      .single();

    if (userError) {
      console.error(`[Backend] DATABASE SYNC ERROR (Google): ${userError.code} - ${userError.message}`);

      let clientMessage = 'Database synchronization failed.';
      if (userError.code === '42P01') {
        clientMessage = 'Table "users" not found in public schema. Ensure migrations are run.';
      }

      return res.status(500).json({
        success: false,
        message: clientMessage,
        debug: userError.message
      });
    }

    console.log(`[Backend] Google Login Success: ${user.email} (${user.id})`);
    res.status(200).json({
      success: true,
      token: generateToken(user.id),
      user
    });
  } catch (error) {
    console.error(`[Backend] Fatal Google Login Error: ${error.message}`);
    res.status(500).json({ success: false, message: 'Internal server error during Google login' });
  }
};

exports.guestLogin = async (req, res) => {
  console.log(`[Backend] Initializing Guest Session...`);
  try {
    const guestId = uuidv4();
    const guestUser = {
      id: guestId,
      full_name: 'Guest User',
      email: `guest_${guestId.substring(0, 8)}@bizleap.guest`,
      login_provider: 'guest',
      is_guest: true,
      created_at: new Date().toISOString()
    };

    console.log(`[Backend] Guest Session Success: ${guestId}`);
    res.status(200).json({
      success: true,
      token: generateToken(guestId),
      user: guestUser
    });
  } catch (error) {
    console.error(`[Backend] Guest Initialization Error: ${error.message}`);
    res.status(500).json({ success: false, message: 'Guest initialization failed' });
  }
};

exports.requestOtp = async (req, res) => {
  const { email } = req.body;
  console.log(`[Backend] Requesting OTP for: ${email}`);

  try {
    const { error } = await supabase.auth.signInWithOtp({
      email,
      options: {
        shouldCreateUser: true,
      }
    });
    if (error) {
      console.error(`[Backend] OTP Request Error: ${error.message}`);
      throw error;
    }
    console.log(`[Backend] OTP Sent Successfully`);
    res.status(200).json({ success: true, message: 'OTP sent to email' });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
};

exports.verifyOtp = async (req, res) => {
  const { email, token } = req.body;
  console.log(`[Backend] Verifying OTP for: ${email}`);

  try {
    const { data, error } = await supabase.auth.verifyOTP({
      email,
      token,
      type: 'email'
    });
    if (error) {
      console.error(`[Backend] OTP Verification Error: ${error.message}`);
      throw error;
    }

    // Check if user exists in public.users, if not, create them (auto-sync)
    const { data: user, error: userError } = await supabase
      .from('users')
      .upsert({
        id: data.user.id,
        email: email,
        login_provider: 'email',
        last_login: new Date().toISOString()
      })
      .select()
      .single();

    if (userError) {
      console.error(`[Backend] Database Sync Error (OTP): ${userError.message}`);
      throw userError;
    }

    console.log(`[Backend] OTP Verification Success: ${user.id}`);
    res.status(200).json({
      success: true,
      token: generateToken(data.user.id),
      user
    });
  } catch (error) {
    res.status(400).json({ success: false, message: 'Invalid or expired OTP' });
  }
};

exports.getMe = async (req, res) => {
  res.status(200).json({
    success: true,
    user: req.user
  });
};

const supabase = require('../config/supabase');

// MOCK AI LOGIC - Replace with Gemini API integration
exports.synthesizeAsset = async (req, res) => {
  const { prompt, style, assetType } = req.body;
  const userId = req.user.id;

  console.log(`[AI] Synthesizing ${assetType} for user ${userId}...`);

  try {
    // 1. Simulate AI Generation Delay
    await new Promise(resolve => setTimeout(resolve, 2000));

    // 2. Mock Image URL (In production, this would be a Stability AI / DALL-E / Gemini output)
    const mockImageUrl = `https://picsum.photos/seed/${Math.random()}/1024/1024`;

    // 3. Save to Asset Vault in Supabase
    const { data: asset, error: assetError } = await supabase
      .from('marketing_assets')
      .insert([
        {
          user_id: userId,
          prompt,
          style,
          asset_type: assetType || 'image',
          image_url: mockImageUrl,
          metadata: { engine: 'gemini-pro-vision', model: 'v1' }
        }
      ])
      .select()
      .single();

    if (assetError) throw assetError;

    res.status(200).json({
      success: true,
      asset
    });
  } catch (error) {
    console.error(`[AI Error] ${error.message}`);
    res.status(500).json({ success: false, message: 'AI Synthesis failed', error: error.message });
  }
};

exports.getAssetVault = async (req, res) => {
  try {
    const { data: assets, error } = await supabase
      .from('marketing_assets')
      .select('*')
      .eq('user_id', req.user.id)
      .order('created_at', { ascending: false });

    if (error) throw error;

    res.status(200).json({
      success: true,
      assets
    });
  } catch (error) {
    res.status(500).json({ success: false, message: 'Failed to fetch vault' });
  }
};

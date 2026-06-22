const supabase = require('../config/supabase');

exports.getLeads = async (req, res) => {
  try {
    const { data: leads, error } = await supabase
      .from('leads')
      .select('*')
      .eq('owner_id', req.user.id)
      .order('lead_score', { ascending: false });

    if (error) throw error;

    res.status(200).json({ success: true, leads });
  } catch (error) {
    res.status(500).json({ success: false, message: 'Failed to fetch leads' });
  }
};

exports.addLead = async (req, res) => {
  const { fullName, email, phone, company } = req.body;

  try {
    // Neural Lead Scoring (Simulated)
    const leadScore = Math.floor(Math.random() * 100);

    const { data: lead, error } = await supabase
      .from('leads')
      .insert([
        {
          owner_id: req.user.id,
          full_name: fullName,
          email,
          phone,
          company,
          lead_score: leadScore,
          status: 'hot'
        }
      ])
      .select()
      .single();

    if (error) throw error;

    res.status(201).json({ success: true, lead });
  } catch (error) {
    res.status(500).json({ success: false, message: 'Failed to add lead' });
  }
};

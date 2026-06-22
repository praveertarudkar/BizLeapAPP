require('dotenv').config();
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');

const app = express();

// Security & Middleware
app.use(helmet());
app.use(cors());
app.use(express.json());
app.use(morgan('dev'));

// Basic Health Check (Test this in browser: http://localhost:3000/health)
app.get('/health', (req, res) => {
  res.status(200).json({
    status: 'active',
    environment: process.env.NODE_ENV,
    supabase_connected: !!process.env.SUPABASE_URL
  });
});

// Import Routes
const authRoutes = require('./routes/auth.routes');
const aiRoutes = require('./routes/ai.routes');
const crmRoutes = require('./routes/crm.routes');

app.use('/api/v1/auth', authRoutes);
app.use('/api/v1/ai', aiRoutes);
app.use('/api/v1/crm', crmRoutes);

const PORT = process.env.PORT || 3000;

// Listen on 0.0.0.0 to allow Emulator/Device access
app.listen(PORT, '0.0.0.0', () => {
  console.log('====================================================');
  console.log(`🚀 BIZLEAP OS ENGINE: http://localhost:${PORT}`);
  console.log(`📡 ANDROID BRIDGE:   http://10.0.2.2:${PORT}`);
  console.log('====================================================');
});

// Advanced Error Logging
app.use((err, req, res, next) => {
  console.error(`[ERROR] ${err.name}: ${err.message}`);
  res.status(err.status || 500).json({
    success: false,
    message: err.message || 'Internal Server Error',
    type: err.name
  });
});

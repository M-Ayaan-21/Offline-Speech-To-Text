const express = require('express');
const cors = require('cors');
const multer = require('multer');
const path = require('path');
const fs = require('fs');
require('dotenv').config();

const database = require('./database');
const { transcribeAudio } = require('./sttService');

const app = express();
const PORT = process.env.PORT || 5050;

app.use(cors());
app.use(express.json());

const uploadDir = './uploads';
if (!fs.existsSync(uploadDir)) fs.mkdirSync(uploadDir, { recursive: true });

const storage = multer.diskStorage({
  destination: (req, file, cb) => cb(null, uploadDir),
  filename: (req, file, cb) => {
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1E9);
    cb(null, uniqueSuffix + path.extname(file.originalname));
  }
});

const upload = multer({ storage, limits: { fileSize: 50 * 1024 * 1024 } });

app.get('/api/health', (req, res) => res.json({ status: 'ok' }));

app.post('/api/transcribe', upload.single('audio'), async (req, res) => {
  try {
    if (!req.file) return res.status(400).json({ message: 'No audio file' });
    
    const result = await transcribeAudio(req.file.path);
    await database.saveTranscription(req.file.originalname, result.transcription);
    fs.unlinkSync(req.file.path);
    
    res.json({ success: true, transcription: result.transcription, filename: req.file.originalname });
  } catch (error) {
    console.error('Error:', error);
    if (req.file && fs.existsSync(req.file.path)) fs.unlinkSync(req.file.path);
    res.status(500).json({ success: false, message: error.message });
  }
});

app.get('/api/transcriptions', async (req, res) => {
  try {
    const data = await database.getAllTranscriptions();
    res.json({ success: true, data });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});

app.delete('/api/transcriptions/:id', async (req, res) => {
  try {
    await database.deleteTranscription(req.params.id);
    res.json({ success: true });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});

app.listen(PORT, async () => {
  console.log(`🚀 Backend server running on http://localhost:${PORT}`);
  try {
    await database.testConnection();
    console.log('✅ Connected to PostgreSQL database');
  } catch (error) {
    console.error('❌ Database error:', error.message);
  }
});

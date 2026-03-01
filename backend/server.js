const express = require('express');
const cors = require('cors');
const multer = require('multer');
const path = require('path');
const { v4: uuidv4 } = require('uuid');
const fs = require('fs');
const WebSocket = require('ws');

require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors());
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true }));

// Multer configuration for file uploads
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    const uploadDir = 'uploads/';
    if (!fs.existsSync(uploadDir)) {
      fs.mkdirSync(uploadDir, { recursive: true });
    }
    cb(null, uploadDir);
  },
  filename: (req, file, cb) => {
    cb(null, `${Date.now()}-${uuidv4()}${path.extname(file.originalname)}`);
  }
});

const upload = multer({ storage });

// In-memory storage for sessions and chats (in production, use database)
const sessions = new Map();
const chats = new Map();

// Generate new session
app.post('/api/session', (req, res) => {
  const sessionId = uuidv4();
  sessions.set(sessionId, {
    id: sessionId,
    createdAt: new Date(),
    chats: []
  });
  
  res.json({ sessionId });
});

// Get session info
app.get('/api/session/:sessionId', (req, res) => {
  const { sessionId } = req.params;
  const session = sessions.get(sessionId);
  
  if (!session) {
    return res.status(404).json({ error: 'Session not found' });
  }
  
  res.json(session);
});

// Create new chat in session
app.post('/api/session/:sessionId/chat', (req, res) => {
  const { sessionId } = req.params;
  const session = sessions.get(sessionId);
  
  if (!session) {
    return res.status(404).json({ error: 'Session not found' });
  }
  
  const chatId = uuidv4();
  const newChat = {
    id: chatId,
    sessionId,
    createdAt: new Date(),
    messages: [],
    title: 'New Chat'
  };
  
  session.chats.push(newChat);
  chats.set(chatId, newChat);
  
  res.json(newChat);
});

// Upload file endpoint
app.post('/api/upload', upload.single('file'), (req, res) => {
  if (!req.file) {
    return res.status(400).json({ error: 'No file uploaded' });
  }
  
  res.json({
    filename: req.file.filename,
    originalName: req.file.originalname,
    size: req.file.size,
    path: req.file.path
  });
});

// Process message with neural network API
app.post('/api/chat/:chatId/message', async (req, res) => {
  const { chatId } = req.params;
  const { message, sessionId, attachments } = req.body;
  
  const chat = chats.get(chatId);
  if (!chat) {
    return res.status(404).json({ error: 'Chat not found' });
  }
  
  // Add user message to chat
  const userMessage = {
    id: uuidv4(),
    type: 'user',
    content: message,
    timestamp: new Date(),
    attachments: attachments || []
  };
  
  chat.messages.push(userMessage);
  
  // Simulate API call to neural network (replace with actual API call)
  const aiResponse = await simulateNeuralNetworkResponse(message, attachments);
  
  const aiMessage = {
    id: uuidv4(),
    type: 'ai',
    content: aiResponse,
    timestamp: new Date()
  };
  
  chat.messages.push(aiMessage);
  
  res.json({
    userMessage,
    aiMessage,
    chat
  });
});

// Simulate neural network API response
async function simulateNeuralNetworkResponse(message, attachments) {
  // In real implementation, this would call actual neural network API
  // with the message and attachments
  
  return `AI Response to: "${message}" with ${attachments ? attachments.length : 0} attachments`;
}

// WebSocket server for real-time communication
const server = app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});

const wss = new WebSocket.Server({ server });

wss.on('connection', (ws) => {
  console.log('New client connected');
  
  ws.on('message', (data) => {
    try {
      const message = JSON.parse(data);
      
      // Broadcast message to all clients
      wss.clients.forEach((client) => {
        if (client.readyState === WebSocket.OPEN) {
          client.send(JSON.stringify(message));
        }
      });
    } catch (error) {
      console.error('Error parsing WebSocket message:', error);
    }
  });
  
  ws.on('close', () => {
    console.log('Client disconnected');
  });
});

module.exports = app;
import React, { useState, useEffect, useRef } from 'react';
import { useDropzone } from 'react-dropzone';
import { v4 as uuidv4 } from 'uuid';

const App = () => {
  const [sessionId, setSessionId] = useState(null);
  const [chats, setChats] = useState([]);
  const [activeChat, setActiveChat] = useState(null);
  const [message, setMessage] = useState('');
  const [messages, setMessages] = useState([]);
  const [attachments, setAttachments] = useState([]);
  const [isSending, setIsSending] = useState(false);
  const messagesEndRef = useRef(null);

  // Initialize session
  useEffect(() => {
    // Check if we have a session in localStorage
    const storedSessionId = localStorage.getItem('neuralApiSessionId');
    if (storedSessionId) {
      setSessionId(storedSessionId);
      loadSessionData(storedSessionId);
    } else {
      createNewSession();
    }
  }, []);

  // Scroll to bottom of messages
  useEffect(() => {
    scrollToBottom();
  }, [messages]);

  const scrollToBottom = () => {
    messagesEndRef.current?.scrollIntoView({ behavior: 'smooth' });
  };

  const createNewSession = async () => {
    try {
      const response = await fetch('/api/session', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
      });
      const data = await response.json();
      setSessionId(data.sessionId);
      localStorage.setItem('neuralApiSessionId', data.sessionId);
      setChats([]);
      setActiveChat(null);
      setMessages([]);
    } catch (error) {
      console.error('Error creating session:', error);
    }
  };

  const loadSessionData = async (sessionId) => {
    try {
      const response = await fetch(`/api/session/${sessionId}`);
      const sessionData = await response.json();
      setChats(sessionData.chats);
    } catch (error) {
      console.error('Error loading session:', error);
    }
  };

  const createNewChat = async () => {
    if (!sessionId) return;

    try {
      const response = await fetch(`/api/session/${sessionId}/chat`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
      });
      const newChat = await response.json();
      
      setChats(prev => [...prev, newChat]);
      setActiveChat(newChat);
      setMessages(newChat.messages || []);
      setAttachments([]);
    } catch (error) {
      console.error('Error creating chat:', error);
    }
  };

  const { getRootProps, getInputProps } = useDropzone({
    onDrop: (acceptedFiles) => {
      const newAttachments = acceptedFiles.map(file => ({
        id: uuidv4(),
        file,
        name: file.name,
        size: file.size,
        type: file.type,
        preview: URL.createObjectURL(file)
      }));
      setAttachments(prev => [...prev, ...newAttachments]);
    },
    multiple: true
  });

  const removeAttachment = (id) => {
    setAttachments(prev => prev.filter(att => att.id !== id));
  };

  const sendMessage = async () => {
    if ((!message.trim() && attachments.length === 0) || !activeChat || isSending) {
      return;
    }

    setIsSending(true);

    try {
      // Prepare attachments data
      const attachmentData = attachments.map(att => ({
        name: att.name,
        size: att.size,
        type: att.type
      }));

      // Send message to backend
      const response = await fetch(`/api/chat/${activeChat.id}/message`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          message: message,
          sessionId: sessionId,
          attachments: attachmentData
        })
      });

      const data = await response.json();

      // Update messages with both user and AI responses
      setMessages(prev => [...prev, data.userMessage, data.aiMessage]);

      // Update active chat in chats list
      setChats(prev => prev.map(chat => 
        chat.id === activeChat.id ? data.chat : chat
      ));

      // Clear input and attachments
      setMessage('');
      setAttachments([]);
    } catch (error) {
      console.error('Error sending message:', error);
    } finally {
      setIsSending(false);
    }
  };

  const handleKeyDown = (e) => {
    if (e.key === 'Enter' && !e.shiftKey) {
      e.preventDefault();
      sendMessage();
    }
  };

  const formatFileSize = (bytes) => {
    if (bytes === 0) return '0 Bytes';
    const k = 1024;
    const sizes = ['Bytes', 'KB', 'MB', 'GB'];
    const i = Math.floor(Math.log(bytes) / Math.log(k));
    return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
  };

  return (
    <div className="app">
      <div className="sidebar">
        <button onClick={createNewSession} className="new-session-btn">
          New Session
        </button>
        <button onClick={createNewChat} className="new-chat-btn">
          New Chat
        </button>
        <div className="chats-list">
          <h3>Chats</h3>
          {chats.map(chat => (
            <div 
              key={chat.id} 
              className={`chat-item ${activeChat?.id === chat.id ? 'active' : ''}`}
              onClick={() => {
                setActiveChat(chat);
                setMessages(chat.messages || []);
              }}
            >
              {chat.title}
            </div>
          ))}
        </div>
      </div>

      <div className="main-content">
        {!activeChat ? (
          <div className="welcome-screen">
            <h2>Welcome to Neural Network API Interface</h2>
            <p>Select or create a chat to start communicating with the AI</p>
          </div>
        ) : (
          <>
            <div className="chat-header">
              <h2>{activeChat.title}</h2>
            </div>

            <div className="messages-container">
              {messages.map(msg => (
                <div key={msg.id} className={`message ${msg.type}`}>
                  <div className="message-content">
                    <p>{msg.content}</p>
                    {msg.attachments && msg.attachments.length > 0 && (
                      <div className="message-attachments">
                        {msg.attachments.map((att, idx) => (
                          <span key={idx} className="attachment-badge">
                            {att.name} ({formatFileSize(att.size)})
                          </span>
                        ))}
                      </div>
                    )}
                  </div>
                  <div className="message-timestamp">
                    {new Date(msg.timestamp).toLocaleTimeString()}
                  </div>
                </div>
              ))}
              <div ref={messagesEndRef} />
            </div>

            <div className="input-area">
              <div {...getRootProps()} className="dropzone">
                <input {...getInputProps()} />
                <p>Drag & drop files here, or click to select</p>
              </div>

              {attachments.length > 0 && (
                <div className="attachments-preview">
                  {attachments.map(att => (
                    <div key={att.id} className="attachment-item">
                      <span>{att.name} ({formatFileSize(att.size)})</span>
                      <button onClick={() => removeAttachment(att.id)}>×</button>
                    </div>
                  ))}
                </div>
              )}

              <div className="message-input-area">
                <textarea
                  value={message}
                  onChange={(e) => setMessage(e.target.value)}
                  onKeyDown={handleKeyDown}
                  placeholder="Type your message here..."
                  disabled={isSending}
                />
                <button 
                  onClick={sendMessage} 
                  disabled={isSending || (!message.trim() && attachments.length === 0)}
                  className="send-button"
                >
                  {isSending ? 'Sending...' : 'Send'}
                </button>
              </div>
            </div>
          </>
        )}
      </div>

      <style jsx>{`
        .app {
          display: flex;
          height: 100vh;
          font-family: Arial, sans-serif;
        }

        .sidebar {
          width: 250px;
          background-color: #f5f5f5;
          padding: 20px;
          border-right: 1px solid #ddd;
          display: flex;
          flex-direction: column;
        }

        .new-session-btn, .new-chat-btn {
          margin-bottom: 20px;
          padding: 10px;
          background-color: #007bff;
          color: white;
          border: none;
          border-radius: 5px;
          cursor: pointer;
        }

        .chats-list h3 {
          margin-top: 0;
        }

        .chat-item {
          padding: 10px;
          margin: 5px 0;
          background-color: #e9ecef;
          border-radius: 5px;
          cursor: pointer;
        }

        .chat-item.active {
          background-color: #007bff;
          color: white;
        }

        .main-content {
          flex: 1;
          display: flex;
          flex-direction: column;
        }

        .welcome-screen {
          flex: 1;
          display: flex;
          flex-direction: column;
          justify-content: center;
          align-items: center;
        }

        .chat-header {
          padding: 20px;
          border-bottom: 1px solid #ddd;
          background-color: #f8f9fa;
        }

        .messages-container {
          flex: 1;
          padding: 20px;
          overflow-y: auto;
        }

        .message {
          margin-bottom: 15px;
          max-width: 80%;
        }

        .message.user {
          margin-left: auto;
        }

        .message.ai {
          margin-right: auto;
        }

        .message-content {
          padding: 10px 15px;
          border-radius: 10px;
          background-color: #e9ecef;
        }

        .message.user .message-content {
          background-color: #007bff;
          color: white;
        }

        .message-timestamp {
          font-size: 0.7em;
          color: #6c757d;
          margin-top: 5px;
          text-align: right;
        }

        .input-area {
          padding: 20px;
          border-top: 1px solid #ddd;
          background-color: #f8f9fa;
        }

        .dropzone {
          border: 2px dashed #ccc;
          border-radius: 5px;
          padding: 10px;
          text-align: center;
          margin-bottom: 10px;
          cursor: pointer;
        }

        .dropzone:hover {
          border-color: #007bff;
        }

        .attachments-preview {
          margin-bottom: 10px;
        }

        .attachment-item {
          display: flex;
          justify-content: space-between;
          align-items: center;
          padding: 5px;
          background-color: #e9ecef;
          border-radius: 3px;
          margin-bottom: 5px;
        }

        .attachment-item button {
          background: none;
          border: none;
          font-size: 1.2em;
          cursor: pointer;
        }

        .message-input-area {
          display: flex;
        }

        textarea {
          flex: 1;
          padding: 10px;
          border: 1px solid #ddd;
          border-radius: 5px 0 0 5px;
          resize: none;
          height: 60px;
        }

        .send-button {
          padding: 10px 20px;
          background-color: #28a745;
          color: white;
          border: none;
          border-radius: 0 5px 5px 0;
          cursor: pointer;
        }

        .send-button:disabled {
          background-color: #6c757d;
          cursor: not-allowed;
        }
      `}</style>
    </div>
  );
};

export default App;
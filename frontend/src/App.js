import React, { useState, useEffect, useRef } from 'react';
import axios from 'axios';
import './App.css';

const API_URL = 'http://localhost:5050/api';

function App() {
  const [file, setFile] = useState(null);
  const [recording, setRecording] = useState(false);
  const [transcription, setTranscription] = useState('');
  const [transcriptions, setTranscriptions] = useState([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  
  const mediaRecorderRef = useRef(null);
  const audioChunksRef = useRef([]);

  useEffect(() => {
    fetchTranscriptions();
  }, []);

  const fetchTranscriptions = async () => {
    try {
      const response = await axios.get(`${API_URL}/transcriptions`);
      setTranscriptions(response.data.data || []);
    } catch (error) {
      console.error('Error fetching transcriptions:', error);
    }
  };

  const handleFileChange = (e) => {
    setFile(e.target.files[0]);
    setError('');
  };

  const handleFileTranscribe = async () => {
    if (!file) {
      setError('Please select a file first');
      return;
    }

    setLoading(true);
    setError('');
    setTranscription('');

    const formData = new FormData();
    formData.append('audio', file);

    try {
      const response = await axios.post(`${API_URL}/transcribe`, formData, {
        headers: { 'Content-Type': 'multipart/form-data' }
      });
      
      setTranscription(response.data.transcription);
      setFile(null);
      fetchTranscriptions();
    } catch (error) {
      setError(error.response?.data?.message || 'Transcription failed');
    } finally {
      setLoading(false);
    }
  };

  const startRecording = async () => {
    try {
      const stream = await navigator.mediaDevices.getUserMedia({ audio: true });
      const mediaRecorder = new MediaRecorder(stream);
      mediaRecorderRef.current = mediaRecorder;
      audioChunksRef.current = [];

      mediaRecorder.ondataavailable = (event) => {
        audioChunksRef.current.push(event.data);
      };

      mediaRecorder.onstop = async () => {
        const audioBlob = new Blob(audioChunksRef.current, { type: 'audio/wav' });
        const audioFile = new File([audioBlob], 'recording.wav', { type: 'audio/wav' });
        
        setLoading(true);
        setError('');
        setTranscription('');

        const formData = new FormData();
        formData.append('audio', audioFile);

        try {
          const response = await axios.post(`${API_URL}/transcribe`, formData, {
            headers: { 'Content-Type': 'multipart/form-data' }
          });
          
          setTranscription(response.data.transcription);
          fetchTranscriptions();
        } catch (error) {
          setError(error.response?.data?.message || 'Transcription failed');
        } finally {
          setLoading(false);
        }

        stream.getTracks().forEach(track => track.stop());
      };

      mediaRecorder.start();
      setRecording(true);
    } catch (error) {
      setError('Microphone access denied');
    }
  };

  const stopRecording = () => {
    if (mediaRecorderRef.current && recording) {
      mediaRecorderRef.current.stop();
      setRecording(false);
    }
  };

  const deleteTranscription = async (id) => {
    try {
      await axios.delete(`${API_URL}/transcriptions/${id}`);
      fetchTranscriptions();
    } catch (error) {
      console.error('Error deleting transcription:', error);
    }
  };

  return (
    <div className="App">
      <h1>🎙️ Offline Speech-to-Text</h1>

      <div className="card">
        <h2>📁 Upload Audio File</h2>
        <input 
          type="file" 
          accept="audio/*" 
          onChange={handleFileChange}
        />
        <button 
          onClick={handleFileTranscribe} 
          disabled={!file || loading}
        >
          {loading ? 'Transcribing...' : 'Transcribe File'}
        </button>
      </div>

      <div className="card">
        <h2>🎤 Record Audio</h2>
        <p>{recording ? 'Recording...' : 'Click "Start Recording" to begin'}</p>
        <button onClick={startRecording} disabled={recording || loading}>
          Start Recording
        </button>
        <button onClick={stopRecording} disabled={!recording}>
          Stop Recording
        </button>
      </div>

      {error && <div className="error">❌ {error}</div>}
      
      {transcription && (
        <div className="card">
          <h2>📝 Transcription Result</h2>
          <p>{transcription}</p>
        </div>
      )}

      <div className="card">
        <h2>📚 Transcription History</h2>
        {transcriptions.length === 0 ? (
          <p>No transcriptions yet</p>
        ) : (
          <ul>
            {transcriptions.map((t) => (
              <li key={t.id}>
                <strong>{t.filename}</strong>
                <p>{t.transcription_text}</p>
                <small>{new Date(t.created_at).toLocaleString()}</small>
                <button onClick={() => deleteTranscription(t.id)}>Delete</button>
              </li>
            ))}
          </ul>
        )}
      </div>
    </div>
  );
}

export default App;

from flask import Flask, request, jsonify
from flask_cors import CORS
import os
import tempfile
import whisper

app = Flask(__name__)
CORS(app)

print("Loading Whisper model (this may take a minute)...")
model = whisper.load_model("base")  # base = 140MB, good accuracy
print("✅ Whisper model loaded successfully")

@app.route('/health', methods=['GET'])
def health():
    return jsonify({'status': 'healthy', 'model_loaded': True}), 200

@app.route('/transcribe', methods=['POST'])
def transcribe():
    try:
        if 'audio' not in request.files:
            return jsonify({'error': 'No audio file'}), 400
        
        audio_file = request.files['audio']
        
        # Save temporarily
        temp_input = tempfile.NamedTemporaryFile(delete=False, suffix='.wav')
        audio_file.save(temp_input.name)
        temp_input.close()
        
        # Transcribe with Whisper
        result = model.transcribe(temp_input.name, language='en')
        transcription = result['text'].strip()
        
        # Cleanup
        os.unlink(temp_input.name)
        
        print(f"✅ Transcription: '{transcription}'")
        
        return jsonify({
            'transcription': transcription,
            'duration': result.get('duration', 0),
            'filename': audio_file.filename
        }), 200
        
    except Exception as e:
        print(f"❌ Error: {str(e)}")
        return jsonify({'error': str(e)}), 500

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=8000, debug=False)

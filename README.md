# Voice Scribe

Browser speech-to-text that works offline ([Whisper](https://github.com/openai/whisper) via Transformers.js),
plus an AI chat that works when you're online.

## Run

```bash
npm install
npm run dev                        # development (no offline support)
npm run build && npm run preview   # production build with the service worker
```

Other commands: `npm test`, `npm run lint`.

## Offline setup

1. Open the production build while online.
2. Wait for **App available offline**.
3. Click **Download / load model** (repeat for each model you want offline).

After that, recording, file transcription and dictation work without internet.

## AI chat

Enter the base URL, model name and API key of any OpenAI-compatible provider that allows browser (CORS) requests.

The key is kept unencrypted in `localStorage`. This suits personal use; for a public multi-user app,
put a backend proxy in front of the provider.

When chat is used, your messages (and the transcript, if **Share transcript** is ticked) are sent to that provider.
Audio never leaves the device.

## Deploying

Serve `dist/` from the root of any static host over HTTPS (required for the microphone and service worker).
The host must allow files of about 29 MB (the speech runtime).

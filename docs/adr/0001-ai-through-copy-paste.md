# AI only through copy and paste, with a strict JSON reply

The app has no AI API key and no server, so it cannot call a model itself. Instead it gives the user a fixed AI Prompt to paste, with a photo, into their own AI chat; the AI replies with one strict JSON block, which the user pastes back and the app validates before saving. We chose this over a paid API to keep the app free and offline; the cost is two manual copy steps per use, and the app must reject any reply that does not match the schema rather than guess.

# ingest

AI-powered nutrition tracking app for iOS.

## Setup

1. Clone the repository
2. Install dependencies:

   ```bash
   npm install
   cd ios && pod install && cd ..
   ```

3. Configure your OpenAI API key:

   - Copy `.env.example` to `.env`
   - Replace `your_openai_api_key_here` with your actual OpenAI API key in `.env`
   - Update `OPENAI_API_KEY` in `openai.ts` with your API key

4. Run the app:
   ```bash
   npm start
   ```

## Features

- Capture photos of food
- AI-powered nutrition analysis using GPT-4.1-mini Vision
- Automatic logging to Apple Health (HealthKit)
- Comprehensive nutrient tracking (macros, vitamins, minerals)

## Requirements

- iOS device with HealthKit support
- OpenAI API key
- Node.js and npm
- Xcode (for iOS development)

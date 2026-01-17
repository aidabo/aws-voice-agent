#!/bin/bash
if [ -f .env.production ]; then
    export $(grep -v '^#' .env.production | xargs)
fi

echo "Listing models..."
curl -s "https://generativelanguage.googleapis.com/v1beta/models?key=$GEMINI_API_KEY" > gemini-models.json
head -n 20 gemini-models.json

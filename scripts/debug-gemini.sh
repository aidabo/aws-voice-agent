#!/bin/bash
if [ -f .env.production ]; then
    export $(grep -v '^#' .env.production | xargs)
fi
node scripts/test-gemini.js

#!/bin/bash

# $1 is the text you highlighted and right-clicked

# Ensure ollama is found (Automator often doesn't see Homebrew paths)
export PATH="/usr/local/bin:/opt/homebrew/bin:$PATH"

# Always clean up ollama resources on exit
cleanup_ollama() {
    # Stop loaded model runners first
    ollama stop all > /dev/null 2>&1 || true
    # Then stop ollama processes (serve/runner)
    pkill -f "/ollama serve" > /dev/null 2>&1 || true
    pkill -f "/ollama runner" > /dev/null 2>&1 || true
    pkill -x ollama > /dev/null 2>&1 || true
    pkill -x Ollama > /dev/null 2>&1 || true
}
trap cleanup_ollama EXIT

# Track if we started ollama
STARTED_OLLAMA=false

# Check if ollama server is running
if ! pgrep -x "ollama" > /dev/null; then
    # Start ollama server in the background
    ollama serve > /dev/null 2>&1 &
    # Wait a moment for the server to start
    sleep 2
    STARTED_OLLAMA=true
fi

# Fetch models from ollama, skip header, quote names, and join with commas
MODEL_LIST=$(ollama list | awk 'NR>1 {print "\"" $1 "\""}' | paste -sd ',' -)

# Fallback if list is empty
if [ -z "$MODEL_LIST" ]; then MODEL_LIST="\"gemma3:27b\""; fi

# Show dialog to choose model
# Use single quotes for the AppleScript command to handle the double quotes in MODEL_LIST correctly
MODEL=$(osascript -e 'choose from list {'"$MODEL_LIST"'} with prompt "Select an Ollama model:"')

# Check if user canceled
if [ "$MODEL" = "false" ]; then
    exit 0
fi
INPUT_TEXT="$1"

# Construct the prompt as requested
PROMPT="Correct the grammatical and spelling errors in the following sentence: '$INPUT_TEXT'

Provide:
1. The grammatically correct sentence
2. A couple of alternative ways to phrase it

Format your response clearly with each option numbered."

# Run ollama CLI
RESPONSE=$(ollama run "$MODEL" "$PROMPT")

# Show a Notification on Mac
osascript -e "display notification \"Grammar check complete\" with title \"Ollama Grammar Check\""

# Show the response in a dialog box and check if user likes it
while true; do
    USER_CHOICE=$(osascript -e 'on run {theText}' -e 'set userButton to button returned of (display dialog theText with title "Grammar Check Result" buttons {"Ask Again", "Accept"} default button "Accept")' -e 'return userButton' -e 'end run' "$RESPONSE")
    
    # If user accepts, break the loop
    if [ "$USER_CHOICE" = "Accept" ]; then
        break
    fi
    
    # If user wants to ask again, show input box for custom prompt
    CUSTOM_PROMPT=$(osascript -e 'set userInput to text returned of (display dialog "Enter your own prompt for the text:" default answer "" with title "Custom Prompt")' -e 'return userInput')
    
    # Check if user canceled
    if [ -z "$CUSTOM_PROMPT" ]; then
        break
    fi
    
    # Run ollama with custom prompt
    FULL_PROMPT="$CUSTOM_PROMPT: '$INPUT_TEXT'"
    RESPONSE=$(ollama run "$MODEL" "$FULL_PROMPT")
done

# Output for Text Replacement
echo "$RESPONSE"

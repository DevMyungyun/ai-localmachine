# Grammar Check for macOS

A macOS Quick Action that uses Ollama to check grammar and spelling in any selected text across your system.

## Features

- Right-click any selected text to check grammar
- Choose from your installed Ollama models
- Get grammatically correct sentence with alternative phrasings
- Interactive refinement: ask custom questions if you're not satisfied with the result
- Automatic resource management: stops Ollama server when done to save system resources

## Prerequisites

### 1. Install Ollama

```bash
# Using Homebrew
brew install ollama
```

Or download from [ollama.ai](https://ollama.ai)

### 2. Pull at least one language model

```bash
# Example: Pull a smaller model
ollama pull gemma2:2b

# Or a larger model for better results
ollama pull gemma2:9b
```

## Setup Instructions

### Step 1: Download the Script

Clone or download this repository:

```bash
git clone <repository-url>
cd ai-localmachine
```

### Step 2: Make the Script Executable

```bash
chmod +x macos/grammar_check_macos.sh
```

### Step 3: Create a Quick Action in Automator

1. Open **Automator** (press `Cmd + Space`, type "Automator")

2. Click **New Document**

3. Select **Quick Action** and click **Choose**

4. Configure the workflow settings at the top:
   - **Workflow receives current**: `text`
   - **in**: `any application`

5. In the left sidebar, search for "Run Shell Script"

6. Drag **Run Shell Script** to the workflow area

7. Configure the Run Shell Script action:
   - **Shell**: `/bin/bash`
   - **Pass input**: `as arguments`

8. Copy and paste the contents of `macos/grammar_check_macos.sh` into the script area

9. Save the Quick Action:
   - Press `Cmd + S`
   - Name it: **Grammar Check with Ollama**
   - Save location will automatically be `~/Library/Services/`

### Step 4: Set Up Keyboard Shortcut (Optional)

1. Open **System Settings** (or **System Preferences** on older macOS)

2. Navigate to:
   - **Keyboard** → **Keyboard Shortcuts** → **Services**

3. Scroll down to **Text** section

4. Find **Grammar Check with Ollama**

5. Click to add a keyboard shortcut (e.g., `Cmd + Shift + G`)

## Usage

### Method 1: Right-Click Menu

1. Select any text in any application
2. Right-click (or Control + Click)
3. Navigate to **Services** → **Grammar Check with Ollama**
4. Choose your preferred model from the dialog
5. View the results

### Method 2: Keyboard Shortcut

1. Select any text in any application
2. Press your configured keyboard shortcut
3. Choose your preferred model from the dialog
4. View the results

### Interactive Refinement

When the results appear:
- Click **Accept** to use the suggested corrections
- Click **Ask Again** to enter a custom prompt and refine the result
  - Example prompts: "Make it more formal", "Simplify this", "Make it sound professional"

## How It Works

1. **Model Selection**: Choose from your installed Ollama models
2. **Grammar Analysis**: The script sends your text to the selected model with a prompt to correct grammar and provide alternatives
3. **Interactive Review**: Review the suggestions and optionally refine with custom prompts
4. **Resource Management**: Automatically stops Ollama if it wasn't already running to save system resources

## Troubleshooting

### "ollama: command not found"

Ensure Ollama is installed and in your PATH:

```bash
# Check if ollama is installed
which ollama

# If not found, reinstall via Homebrew
brew install ollama
```

### No models available

Pull at least one model:

```bash
ollama list  # Check installed models
ollama pull gemma2:2b  # Pull a model
```

### Quick Action doesn't appear

1. Check that the Quick Action is saved in `~/Library/Services/`
2. Log out and log back in, or restart your Mac
3. Ensure the Quick Action is enabled in System Settings → Keyboard → Keyboard Shortcuts → Services

### Permission Issues

If the script can't start Ollama, you may need to grant permissions:

1. Go to **System Settings** → **Privacy & Security** → **Automation**
2. Ensure Automator has necessary permissions

## Customization

### Change the Default Prompt

Edit the `PROMPT` variable in the script (around line 36) to customize the AI's behavior:

```bash
PROMPT="Your custom prompt here: '$INPUT_TEXT'"
```

### Change the Fallback Model

Edit line 23 to set a different fallback model:

```bash
if [ -z "$MODEL_LIST" ]; then MODEL_LIST="\"your-model:tag\""; fi
```

## License

See [LICENSE](LICENSE) file for details.

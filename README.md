# KotoType

<div align="center">

![KotoType Logo](assets/logo/koto-tyoe_banner_transparent.png)

A Mac-native voice-to-text application with high-accuracy transcription powered by OpenAI Whisper, with optional Apple Silicon MLX acceleration.

[![Version](https://img.shields.io/badge/version-1.0.0-blue.svg)](https://github.com/ymuichiro/koto-type/releases/latest)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)
[![Swift](https://img.shields.io/badge/Swift-6.2-orange.svg)](https://swift.org)
[![Python](https://img.shields.io/badge/Python-3.13-blue.svg)](https://python.org)
[![Platform](https://img.shields.io/badge/platform-macOS-lightgrey.svg)](https://www.apple.com/macos)
[![Code of Conduct](https://img.shields.io/badge/code%20of%20conduct-enabled-brightgreen.svg)](CODE_OF_CONDUCT.md)

[![GitHub stars](https://img.shields.io/github/stars/ymuichiro/koto-type?style=social)](https://github.com/ymuichiro/koto-type/stargazers)
[![GitHub forks](https://img.shields.io/github/forks/ymuichiro/koto-type?style=social)](https://github.com/ymuichiro/koto-type/network/members)
[![GitHub issues](https://img.shields.io/github/issues/ymuichiro/koto-type)](https://github.com/ymuichiro/koto-type/issues)
[![GitHub pull requests](https://img.shields.io/github/issues-pr/ymuichiro/koto-type)](https://github.com/ymuichiro/koto-type/pulls)

**[Documentation](#documentation) • [Installation](#installation) • [Usage](#usage) • [Contributing](#contributing) • [Support](#support)**

</div>

## Demo

<p align="center">
  <img
    src="docs/assets/koto-type-demo.gif"
    alt="Animated demo of KotoType recording from the menu bar and inserting transcribed text into a text field on macOS."
    width="640"
  />
</p>

Hold your hotkey, speak, release, and KotoType transcribes your speech and inserts the result at the current cursor position.

## Features

- **Menu Bar Application**: Resides in the menu bar for quick access
- **Push-to-Talk Hotkey**: Hold your configured hotkey to record, release to transcribe (default: `⌘+⌥`)
- **Recording Status Indicator**: The indicator clearly shows recording/processing/warning states
- **Session-Safe Finalization**: If you start another recording before a previous one finishes, each recording finalizes independently in stop order (no mixed chunks)
- **High-Accuracy Transcription**: Powered by OpenAI Whisper, with optional Apple Silicon MLX acceleration
- **Automatic Text Input**: Automatically types transcribed text at the cursor position
- **Audio Preprocessing**: Noise reduction with spectral subtraction and normalization
- **History Management**: Access past transcriptions from the history menu
- **Audio File Import**: Import `wav`/`mp3` files for transcription
- **Auto-Launch**: Toggle auto-start at login
- **First-Time Setup**: Comprehensive setup wizard for permissions and dependencies
- **Open Source**: Fully open-source under MIT License

### Transcription scope (unreleased)

KotoType transcribes speech in its original language; it does not provide translation.
The translation hotkey and target-language setting have been removed from this development version.
Old translation settings are ignored without resetting your other settings, history, or dictionary.
Use the regular recording hotkey for transcription; it does not replace translation.

## Installation

### Quick Start (3 Steps)

1. Install KotoType and FFmpeg (`brew install ffmpeg`)
2. Complete all checks in the Initial Setup window
3. Click a text field, hold hotkey to record, release to transcribe

### Install from DMG (Recommended)

1. Download the latest [KotoType.dmg](https://github.com/ymuichiro/koto-type/releases/latest)
2. Double-click the downloaded DMG file
3. Drag KotoType.app to your Applications folder
4. On first launch, click "Open" when prompted by the security warning

> **Update note**: After upgrading KotoType to a newer version, macOS permissions must be granted again.
> Re-open KotoType and re-allow **Accessibility**, **Microphone**, and **Screen Recording** in `System Settings > Privacy & Security` if prompted.

### Compatibility

- The official packaged release is built and validated for **macOS 26 or later**.
- macOS 14 and 15 **may work through the CPU-only path**. These versions are outside official release support.
- macOS 13 remains a Swift source deployment target only; it is not a supported target for the current packaged runtime dependencies.

### Install FFmpeg (Required)

KotoType validates `ffmpeg` during the initial setup and cannot proceed without it.

```bash
# Homebrew (recommended)
brew install ffmpeg

# Confirm availability
ffmpeg -version
```

Alternative package manager:

```bash
# MacPorts
sudo port install ffmpeg
```

### Build from Source

#### Prerequisites

- macOS 26.0 or later for official packaged release validation
- macOS 14 or 15 may work with the CPU-only source path; see the compatibility note above
- Xcode 15.0 or later
- Python 3.13
- [uv](https://github.com/astral-sh/uv) package manager

> **Compatibility note:** The current release is built and validated on macOS 26 or later. The CPU-only path for macOS 14 and 15 can be checked separately with `bash scripts/check_cpu_only.sh`. The Swift package declares macOS 13 as its source-level deployment target. Packaged runtime compatibility depends on the included dependencies.

#### Installation Steps

1. Clone the repository
```bash
git clone https://github.com/ymuichiro/koto-type.git
cd koto-type
```

2. Install CPU-only dependencies (including dev dependencies)
```bash
make install-deps
```

For MLX acceleration on a supported Apple Silicon environment, use `make install-deps-mlx` instead.

3. Build the application (Python + Swift)
```bash
make build-all
```

4. Create the .app bundle
```bash
cd KotoType
./scripts/create_app.sh
```

5. (Optional) Create the .dmg disk image
```bash
./scripts/create_dmg.sh
```

## Usage

### Using Makefile (Recommended)

All operations can be executed through the Makefile. To see available commands:

```bash
make help
```

#### Application Commands

- `make run-app` - Launch the Swift application
- `make run-server` - Start the Python server (for testing)

#### Testing Commands

- `make test-transcription` - Run audio preprocessing and transcription-related unit tests
- `make test-user-dictionary` - Run user dictionary unit tests
- `make test-smoke-server` - Run packaged server smoke tests
- `make test-benchmark` - Run the reproducible MLX accuracy/latency benchmark (5 measured runs after warmup)
- `make check-benchmark BASELINE=... CANDIDATE=...` - Reject accuracy or speed regressions
- `make test-all` - Run all tests

#### Build Commands

- `make build-server` - Build Python server binary (PyInstaller)
- `make build-app` - Build Swift application
- `make build-all` - Build both Python and Swift
- `make install-deps` - Install Python dependencies (including dev)

#### Utility Commands

- `make clean` - Remove temporary files
- `make view-log` - View server logs
- `make capture-artifacts` - Collect crash-investigation artifacts into `artifacts/runtime/`

### Crash-Resilient Testing Workflow

When validating production-like behavior (especially recording start/stop), preserve evidence before and after each run:

```bash
# 1) Capture baseline
make capture-artifacts

# 2) Execute scenario (launch app, start recording, stop recording)

# 3) Capture post-run evidence
make capture-artifacts
```

If the machine crashes/reboots, run `make capture-artifacts` immediately after login.
Then append a summary entry to:

- `docs/testing/test-ledger.md`
- `docs/operations/restart-storm-runbook.md`

### Launching the Application

If installed from DMG:
1. Launch KotoType from Launchpad
2. Or run: `open /Applications/KotoType.app`

If built from source:
```bash
# Using Makefile (recommended)
make run-app

# Or run directly
cd KotoType
swift run
```

### First-Time Setup

On first launch, the "Initial Setup" screen will appear to verify the following:

1. **Accessibility Permissions** (for keyboard input simulation)
2. **Microphone Permissions** (for recording)
3. **Screen Recording Permissions** (for screen context support)
4. **FFmpeg Command Availability**

#### Step-by-step walkthrough (first launch)

1. Launch KotoType. The `Initial Setup` window opens automatically.
2. Click **Grant Accessibility**.
3. In `System Settings > Privacy & Security > Accessibility`, enable KotoType.
4. Return to KotoType and click **Re-check**.
5. If Accessibility does not switch to passed, wait a few seconds and click **Re-check** again. If still not reflected, click **Restart App** in the setup window and reopen.
6. Click **Grant Microphone**, then choose **Allow** when macOS asks for permission.
7. Click **Grant Screen Recording**, enable KotoType in `System Settings > Privacy & Security > Screen Recording`, then return to the app.
8. If FFmpeg is not detected, install it:

```bash
brew install ffmpeg
ffmpeg -version
```

9. Click **Re-check** until all required items become passed.
10. Click **Finish setup and start** to enter normal menu bar mode.

#### After setup: next 3 actions

1. Click the text field where you want output.
2. Hold your hotkey while speaking.
3. Release the hotkey and wait for automatic text insertion.

#### After updating to a new version

If you update KotoType, macOS permissions need to be assigned again for the new app version.

1. Reopen KotoType after the update finishes.
2. Re-check **Accessibility**, **Microphone**, and **Screen Recording** in `System Settings > Privacy & Security`.
3. If KotoType shows the setup window again, complete the permission checks before using dictation.

#### Fast fixes (first day)

- **App blocked and won’t open**: System Settings > Privacy & Security > `Open Anyway`
- **Hotkey does not start recording**: Re-enable KotoType in Accessibility
- **Recorded but text not inserted**: Confirm editable cursor focus + Accessibility permission
- **FFmpeg check failed**: `brew install ffmpeg` then `ffmpeg -version`, reopen app

If the FFmpeg check fails, install or reinstall FFmpeg and restart KotoType:

```bash
brew install ffmpeg
ffmpeg -version
```

> **Note**: Due to licensing considerations, FFmpeg is not bundled with the distribution.  
> You must have `ffmpeg` installed on your system (e.g., `brew install ffmpeg`).
>
> The distributed `.app`/`.dmg` includes the `whisper_server` binary, so Python and uv are not required for end users.
> During development only, if the bundled binary is not found, it falls back to `uv run`/`.venv` execution.

### Basic Operation

#### First dictation walkthrough

1. Confirm setup is complete and the KotoType icon is visible in the menu bar.
2. Open the app where you want text input (Notes, Slack, browser form, etc.).
3. Click the target text field so the cursor is active.
4. Hold the configured hotkey (default: **⌘+⌥**) to begin recording.
5. Keep holding the hotkey while speaking.
6. Release the hotkey to stop recording and trigger finalization.
7. After you release the hotkey, KotoType finalizes transcription and inserts only finalized text.
8. The live-dictation processing timer starts only after you release the hotkey. It covers queue wait, transcription, and final text insertion. Time while you are still holding the hotkey and recording is not counted.
9. The default post-recording finalize timeout is 10 minutes, and values above 10 minutes are not available. You can change it in "Settings... > Batch > Post-recording finalize timeout".
10. If you start another recording before a previous finalize completes, KotoType queues both and finalizes each recording independently in stop order.
11. If no text is inserted, re-check Accessibility permission and confirm the cursor is focused in an editable field.

#### Other daily operations

1. (Optional) Change hotkey: "Settings... > Hotkey"
2. (Optional) Transcribe files: "Import Audio File..." (`wav`/`mp3`)
3. (Optional) Review past results: "History..."
4. Quit app: "Quit" or **Cmd+Q**

## Security Warning

This app is currently distributed without Apple Developer ID signing or notarization, so you may see a Gatekeeper warning on first launch.

### Unsigned App Launch Steps by macOS Version

Use the steps for your macOS version when KotoType is blocked.

| macOS version | What to do |
| --- | --- |
| 26 | 1) Try to open KotoType once from Finder. 2) Open `System Settings > Privacy & Security`. 3) In Security, click **Open Anyway** and confirm. |
| 15 / 14 | 1) Try to open KotoType once from Finder. 2) Open `System Settings > Privacy & Security`. 3) In Security, click **Open Anyway** and confirm. |

Apple references:
- [Open a Mac app from an unknown developer](https://support.apple.com/guide/mac-help/open-a-mac-app-from-an-unknown-developer-mh40616/mac)

> `Open Anyway` is a Gatekeeper setting in Privacy & Security. Firewall settings are not part of this launch flow in Apple’s documented steps.

### If You See a Warning

**Method 1: Right-click and "Open"**
1. Right-click or Ctrl+click on the app
2. Select "Open"

**Method 2: Allow in Privacy & Security**
1. Go to System Settings, then open Privacy & Security
2. Click "Open"

This is normal behavior for apps that are not Developer ID signed and notarized. After approval, the app will launch normally.

## Project Structure

```
koto-type/
├── python/
│   └── whisper_server.py       # Whisper server
├── tests/
│   └── python/                 # Python tests
│       ├── smoke_whisper_server_binary.py
│       ├── test_audio_preprocess.py
│       └── test_user_dictionary.py
├── KotoType/                     # Swift app
│   ├── Sources/KotoType/
│   │   ├── App/               # Entry point and path resolution
│   │   ├── Audio/             # Recording
│   │   ├── Input/             # Hotkey/input handling
│   │   ├── Transcription/     # Python process communication & batch control
│   │   ├── UI/                # Menu bar/settings UI
│   │   └── Support/           # Logger/settings/permissions
│   ├── Package.swift
│   └── scripts/
│       ├── create_app.sh        # App creation script
│       └── create_dmg.sh       # DMG creation script
├── pyproject.toml            # Python dependencies
├── LICENSE                    # MIT License
└── README.md                  # This file
```

## Testing

Run local validation from the commit you intend to submit or release. Record the Git
commit, macOS version, commands, and results in the PR or release record.

```bash
git rev-parse HEAD
sw_vers -productVersion
make check-local
```

`make check-local` restores locked dependencies, compiles the Python entry point,
runs Ruff and Ty, runs the Python tests and tracked-file secret scan, and runs the
Swift tests against `Package.resolved`.

For CPU-only compatibility on a Mac running macOS 14 or 15, run
`bash scripts/check_cpu_only.sh` in a separate checkout. The script resets that
checkout's `.venv` to CPU-only dependencies, runs the Python suite, builds the
backend, and runs its healthcheck. **CPU-only Compatibility** can also be run
manually on the macOS 15 GitHub-hosted runner. macOS 14 uses the local procedure.
Run benchmarks on an Apple Silicon Mac with `make test-benchmark`, or dispatch
**Transcription Benchmark** when a GitHub-hosted macOS 15 reference is needed.

### Using Makefile (Recommended)

```bash
# Transcription tests
make test-transcription

# Packaged server smoke tests
make test-smoke-server

# Reproducible accuracy and latency benchmark
make test-benchmark

# Compare two benchmark result files; exits non-zero on any regression
make check-benchmark BASELINE=path/to/baseline.json CANDIDATE=path/to/candidate.json

# Run the Python test suite and secret scan
make test-all
```

### Manual Testing

```bash
# Audio preprocessing / transcription-related tests
uv run python tests/python/test_audio_preprocess.py

# User dictionary tests
uv run python tests/python/test_user_dictionary.py

# Packaged server smoke test (after `make build-server`)
uv run python tests/python/smoke_whisper_server_binary.py dist/whisper_server
```

### Viewing Server Logs

```bash
# Using Makefile
make view-log

# Or directly
tail -100 ~/Library/Application\ Support/koto-type/server.log
```

### Noise Preprocessing

Live recording enables Apple Voice Processing before writing batch audio, then the Python backend applies a fixed office-oriented pipeline: light high-pass / low-pass filtering plus stationary denoise. Dynamic normalization and auto gain are intentionally not part of the standard path because they can amplify distant background speech.

For compatibility debugging only, preprocessing can be bypassed:

```bash
export KOTOTYPE_SKIP_AUDIO_PREPROCESSING=1
```

If Apple Voice Processing causes device-specific capture issues, disable only that capture-stage processing:

```bash
export KOTOTYPE_DISABLE_APPLE_VOICE_PROCESSING=1
```

### VAD Intensity for Noisy Environments

By default, VAD is set slightly stricter for noisy environments. To revert to traditional settings:

```bash
export KOTOTYPE_VAD_STRICT=0
```

### Type Checking and Linting

```bash
# Type checking (ty)
.venv/bin/ty check python/

# Linting (ruff)
.venv/bin/ruff check python tests/python

# Formatting
.venv/bin/ruff format python tests/python
```

## Development

### Building

```bash
# Using Makefile (recommended)
make build-all    # Build both Python and Swift
make build-server # Build Python server binary only
make build-app    # Build Swift app only

# Or run directly
cd KotoType
swift build
```

### Running

```bash
# Using Makefile (recommended)
make run-app

# Or run directly
cd KotoType
swift run
```

### Installing Dependencies

```bash
# Using Makefile (recommended)
make install-deps

# Or run directly (Apple Silicon with MLX acceleration)
uv sync --extra mlx --extra dev

# CPU-only environment (for example, macOS 14/15 compatibility checks)
uv sync --extra dev
```

### Cleanup

```bash
# Using Makefile
make clean
```

### Distribution Build

```bash
# Complete build process
make install-deps  # Install dependencies
make build-all     # Build Python + Swift
cd KotoType
./scripts/create_app.sh    # Create .app bundle
./scripts/create_update_zip.sh  # Create Sparkle update .zip
./scripts/create_dmg.sh    # Create .dmg disk image (optional)
```

## Release Process

After validating and approving the release commit on `main`, create and push a new
tag in the form `v<VERSION>.<build>` using the [Sparkle release runbook](docs/operations/sparkle-release-runbook.md).
The tag starts **Build and Release**, which builds the macOS app, runs packaged
backend smoke tests, and publishes the DMG, update ZIP, and signed `appcast.xml`
after their checks pass. Sparkle signing requires the `SPARKLE_PUBLIC_ED_KEY` and
`SPARKLE_PRIVATE_ED_KEY` GitHub secrets. Update `VERSION` to change the base version.

For changes to the public site under `docs/`, run **Deploy GitHub Pages** manually
with `main` selected after the changes are merged. Sparkle reads the appcast from
GitHub Releases. The DMG requires system `ffmpeg` during initial setup.

### About PyInstaller

The Python server is packaged as a single executable using PyInstaller:

- **Command**: `uv run --extra dev pyinstaller --onefile --name whisper_server ...`
- **Output**: `dist/whisper_server`
- **Embedded at**: `.app/Contents/Resources/whisper_server`
- **C Extensions**: faster-whisper and ctranslate2 are automatically collected

## Troubleshooting

### Microphone Permissions
Allow microphone access on first launch when prompted.

### Whisper Model Download
The Whisper model (`large-v3-turbo`) is downloaded on first launch. On Apple Silicon, the MLX checkpoint may also be downloaded the first time the MLX backend is used.

### Hotkey Not Working
Enable KotoType in System Settings > Privacy & Security > Accessibility, and confirm you are holding the configured hotkey (default: `⌘+⌥`).

### Python Server Binary Not Found
When creating distribution `.app`/`.dmg`, run `make build-server` to create `dist/whisper_server` before running `./scripts/create_app.sh`.

### PyInstaller Errors
Ensure dev dependencies are properly installed:
```bash
make install-deps
```

## Releases

Release binaries are available on the [Releases page](https://github.com/ymuichiro/koto-type/releases).

## Contributing

We welcome contributions from the community! Please see [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines on how to contribute.

### Quick Start for Contributors

```bash
# Fork and clone the repository
git clone https://github.com/YOUR_USERNAME/koto-type.git
cd koto-type

# Install dependencies
make install-deps

# Run tests
make test-all

# Start development
make run-app
```

See [CONTRIBUTING.md](CONTRIBUTING.md) for detailed information on:

- Development environment setup
- Code style guidelines
- Testing requirements
- Pull request process
- Reporting bugs and feature requests

## License

[MIT License](LICENSE) © 2025 KotoType Contributors

## Documentation

- **[CHANGELOG.md](CHANGELOG.md)**: Version history and release notes
- **[DESIGN.md](DESIGN.md)**: Technical design documentation
- **[SECURITY.md](SECURITY.md)**: Security policy and reporting
- **[SUPPORT.md](SUPPORT.md)**: Getting help and troubleshooting
- **[docs/operations/sparkle-release-runbook.md](docs/operations/sparkle-release-runbook.md)**: Sparkle release and key-management runbook

## Acknowledgments

- [OpenAI Whisper](https://github.com/openai/whisper) for the speech recognition model
- [faster-whisper](https://github.com/SYSTRAN/faster-whisper) for the optimized Whisper implementation
- [MLX](https://github.com/ml-explore/mlx) and [mlx-whisper](https://github.com/ml-explore/mlx-examples/tree/main/whisper) for Apple Silicon acceleration
- The open-source community for various tools and libraries

---

<div align="center">

Made with ❤️ by [KotoType Contributors](CONTRIBUTORS.md)

[⬆ Back to top](#kototype)

</div>

## Limitations

- **Microphone Permission**: Must be granted in System Settings
- **Accessibility Permission**: Required for hotkeys and keyboard simulation
- **Whisper Model**: `large-v3-turbo` download on first launch (several GB)

## Roadmap

- [x] Multiple transcription language options
- [x] Customizable keyboard shortcuts
- [x] Manual update checks (Sparkle + appcast feed)
- [ ] Automatic update checks and installation
- [ ] Enhanced settings UI

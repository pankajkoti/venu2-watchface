# Venu Health Face - Garmin Watch Face

A comprehensive watch face for Garmin Venu 2 (and other Venu series) that displays time along with key health and fitness metrics.

## Features

- **Time** - Large, easy-to-read digital time (12/24 hour format based on device settings)
- **Date & Day** - Day of week and date displayed below time
- **Heart Rate** - Current heart rate with live updates
- **Steps** - Daily step count with smart formatting (e.g., "12.5k")
- **Distance** - Kilometers walked today
- **Calories** - Total calories burned
- **Body Battery** - Garmin's Body Battery energy level
- **Sleep** - Last night's sleep duration
- **Device Battery** - Watch battery percentage with color indicator

## Design

- **AMOLED Optimized** - Pure black background to save battery on AMOLED displays
- **Color-Coded Metrics** - Each metric has its own accent color for quick identification
- **Clean Layout** - Organized grid layout for easy reading at a glance

## Compatible Devices

- Garmin Venu 2
- Garmin Venu 2S
- Garmin Venu 2 Plus
- Garmin Venu
- Garmin Venu 3 / 3S
- Garmin Venu Sq / Sq 2

## Building

### Prerequisites

1. **Connect IQ SDK** - Install via Homebrew:
   ```bash
   brew install --cask connectiq
   ```

2. **Java** - Required for the Monkey C compiler:
   ```bash
   brew install openjdk
   sudo ln -sfn /opt/homebrew/opt/openjdk/libexec/openjdk.jdk /Library/Java/JavaVirtualMachines/openjdk.jdk
   ```

3. **Device Files** - Open the ConnectIQ SDK Manager app and download Venu 2 device files

### Build Commands

```bash
# Set Java in PATH (add to ~/.zshrc for persistence)
export PATH="/opt/homebrew/opt/openjdk/bin:$PATH"

# Navigate to project
cd venu2-watchface

# Build for Venu 2
monkeyc -d venu2 -f monkey.jungle -o bin/VenuHealthFace.prg -y /path/to/developer_key.der

# Run in simulator
monkeydo bin/VenuHealthFace.prg venu2
```

### First-Time Setup: Developer Key

You need a developer key to sign your app:

1. Open **ConnectIQ** app from Applications
2. Go to **File > Generate Developer Key**
3. Save the `.der` file somewhere safe
4. Use it with the `-y` flag when building

### Using VS Code / Cursor

1. Install the **Monkey C** extension
2. Open this folder
3. Use Command Palette: `Monkey C: Build Current Project`

## Project Structure

```
venu2-watchface/
├── manifest.xml                    # App manifest (devices, permissions)
├── monkey.jungle                   # Build configuration
├── README.md
├── source/
│   ├── VenuWatchFaceApp.mc        # Main app entry point
│   └── VenuWatchFaceView.mc       # Watch face view with all drawing logic
└── resources/
    ├── drawables/
    │   ├── drawables.xml          # Drawable resources definition
    │   └── launcher_icon.png      # App icon (60x60)
    ├── layouts/
    │   └── layout.xml             # Layout definition
    └── strings/
        └── strings.xml            # String resources
```

## Customization

### Colors

Edit the color constants at the top of `VenuWatchFaceView.mc`:

```monkey-c
private const COLOR_HEART = 0xFF4757;       // Coral red
private const COLOR_STEPS = 0x2ED573;       // Green
private const COLOR_DISTANCE = 0x1E90FF;    // Blue
private const COLOR_CALORIES = 0xFFA502;    // Orange
private const COLOR_BATTERY_BODY = 0x7B68EE; // Purple
private const COLOR_SLEEP = 0x9B59B6;       // Violet
```

### Layout

Modify the `drawHealthMetrics()` function to rearrange or resize elements.

## Installing on Your Watch

1. Build the `.prg` file
2. Connect your Venu 2 via USB
3. Copy the `.prg` file to: `GARMIN/APPS/` on your watch
4. Disconnect and select the watch face on your device

Or use the **Connect IQ Store** to publish and install wirelessly.

## License

MIT License - Feel free to modify and share!


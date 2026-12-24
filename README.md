# WildCat

**WildCat** is a World of Warcraft: Forever addon engineered specifically for Feral Druids (Cat Form, Bear Form, and Dire Bear Form). It tracks damage-over-time effects, debuffs on your target, key cooldowns, power (Energy/Rage), and combo points in a clean, modular, and highly customizable UI.

---

## Features

### 1. Form-Aware Display
- **Automatic Form Detection**: Automatically switches between **Cat Form** and **Bear Form / Dire Bear Form**.
- **Clean Concealment**: Automatically hides when in humanoid form, Travel Form, Aquatic Form, Flight Form, or Moonkin Form.

### 2. Combo Points (Cat) & Lacerate Stack Dots (Bear)
- **Cat Form — Symmetrical 5-Circle Layout (`..o..`)**: Two smaller circles on each side of a larger finisher circle in the center, filling outside-in with the center circle crowning 5 Combo Points:
  1. **1 CP**: Far Left
  2. **2 CP**: Far Right
  3. **3 CP**: 2nd Left
  4. **4 CP**: 2nd Right
  5. **5 CP**: Center Finisher (activates radiant crimson-gold pulse)
- **Bear Form — 5 Lacerate Stack Segments**: Five grey segmented rectangles spanning the width of the Rage bar (~half its height) with dark separators that turn red from left to right with each stack of `Lacerate` (1–5) on your current target (automatically hidden when `Lacerate` is not yet unlocked).

### 3. Dedicated Power Bar
- Compact, high-visibility status bar located directly below the combo points.
- **Cat Form**: Tracks **Energy** (0–100+) in vibrant yellow.
- **Bear Form**: Tracks **Rage** (0–100) in crimson red.
- Displays numeric current power value (can be toggled on/off in settings).

### 4. Dynamic Ability & Cooldown Bars

#### Cat Form
- **DoTs (Red, Counts Down)**:
  - `Rake`
  - `Rip`
  - `Pounce`
- **Buff Cooldowns (Cyan, Tracks Cooldown)**:
  - `Shifting Power` (tracks hotbar cooldown timer)
- **Debuffs (Blue, Counts Down)**:
  - `Faerie Fire` / `Faerie Fire (Feral)`
- **Other Cooldowns (Indigo, Disabled by default)**:
  - `Dash`
  - `Feral Charge (Cat)`
  - `Cower`

#### Bear Form
- **DoTs (Red, Counts Down)**:
  - `Lacerate` (includes stack counter, e.g., `x3 8.2s`)
- **Key Attack (Orange, Counts UP Until Ready)**:
  - `Primal Bite` (greys out to 0% when freshly used; ramps up in fill and saturation until 100% full vibrant orange when ready)
- **Debuffs (Blue, Counts Down)**:
  - `Demoralizing Roar`
- **Other Cooldowns (Indigo, Disabled by default)**:
  - `Bash`
  - `Challenging Roar`
  - `Feral Charge (Bear)`
  - `Enrage`
  - `Frenzied Regeneration`
  - `Growl`

### 5. Inactive Bar State & Filtering
- **Player-Only Target Filtering**: Only tracks DoTs and debuffs cast by *you*, preventing interference from other Druids in your party or raid.
- **Automatic Unlock Filtering**: Automatically hides abilities, DoTs, debuffs, and talent-gated spells (such as `Lacerate`, `Primal Bite`, `Shifting Power`, and `Feral Charge`) until they are unlocked/learned on your character. Can be toggled via **Hide abilities not yet unlocked** in settings.
- **Configurable Inactive Behavior**: Defaults to showing bars when inactive (0% fill for DoTs, 100% "Ready" for off-cooldown abilities). Each individual bar has a **Hide inactive** toggle in the configuration menu if you prefer a dynamic display.

### 6. Full Customization Panel & Moving
- **Interactive Positioning**: Type `/wc unlock` to drag the frame anywhere on your screen. Live test bars and combo points are displayed while unlocked so you can position and scale with immediate feedback.
- **Combat Transparency Sliders**: Independent opacity controls for **In-Combat Alpha** (0%–100%) and **Out-of-Combat Alpha** (0%–100%), with smooth transitions when entering or leaving combat (allows partially dimming or completely fading out when out of combat).
- **Fine Sliders**: Adjust Bar Width, Bar Height, Power Bar Height, Spacing, and precise X/Y offsets.
- **Bar Reordering**: Move any bar up or down in the display stack with simple `▲` and `▼` buttons.
- **Color Customization**: Integrated color picker for every individual bar.
- **Enable/Disable**: Toggle any bar on or off at will.

---

## Slash Commands

| Command | Action |
| :--- | :--- |
| `/wc` or `/wildcat` | Open / close the WildCat settings window |
| `/wc unlock` | Unlock the frame to drag and reposition with test preview bars |
| `/wc lock` | Lock the frame in place and resume normal gameplay |
| `/wc reset` | Reset all settings and positions to defaults |
| `/wc debug` | Display live diagnostic info in chat (form, alpha, cooldowns) |

---

## Installation

1. Copy the `WildCat` folder into your World of Warcraft AddOns directory:
   ```text
   World of Warcraft\_forever_\Interface\AddOns\WildCat\
   ```
2. Verify that the files inside the folder include:
   ```text
   WildCat\
     ├── WildCat.toc
     ├── WildCat.lua
     ├── Config.lua
     ├── README.md
     └── Textures\
           ├── circle_fill.tga
           ├── circle_border.tga
           ├── circle_glow.tga
           ├── bar_fill.tga
           └── bar_bg.tga
   ```
3. Launch or reload WoW (`/reload`).
4. Type `/wc unlock` to position the tracker where you like, then `/wc lock` when finished!

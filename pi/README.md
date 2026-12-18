# VIN check handheld (Raspberry Pi 5)

## What it is
A pistol-style handheld: 5 inch touch screen on top, 2D scan engine in the nose,
trigger under the finger, four 21700 cells in the grip. The VIN check app is a copy
stored on the device and served at http://localhost:8080, so scanning works with no
Wi-Fi or data. Marks (Reflashed, Dead battery, No keys, Other) queue on the device
and go to the team log whenever Wi-Fi or LTE is up. Every 15 minutes, when online,
it pulls the app from GitHub, so a new suspect list arrives and the yellow
"New suspect list" bar shows.

Parts and prices: Pi_Handheld_Scanner_Parts.xlsx

## Setup (about 30 minutes, once per device)
1. Flash Raspberry Pi OS (64-bit, with desktop) to the microSD with Raspberry Pi Imager.
   Set the user, Wi-Fi and time zone (America/Toronto) in Imager.
2. Assemble: UPS HAT (E) under the Pi, Touch Display 2 on the DSI port and GPIO pins 2 and 6,
   scan engine, speaker and LTE dongle on USB.
3. Boot, open a terminal, run:
   curl -fsSL https://raw.githubusercontent.com/thanush-claude/vin-check/main/pi/setup.sh | bash
   With LTE, add the carrier's APN at the end:  ... | bash -s -- <APN>
4. Reboot. The app opens full screen. Enter the team passcode once and the worker ID.
5. Pull the trigger on a door-jamb label: green border = good, red border and siren = suspect.

## Scan engine settings
Waveshare module (E) ships in USB keyboard mode, which is what the app expects.
The app checks the VIN with or without an Enter after it. If the module adds a
prefix, scan its "no prefix" setup code from the Waveshare manual.

## Things to know
- Cost is CAD 535 without LTE and CAD 684 with it, before shipping and tax.
  The MUNBYN IPDA101P is CAD 749.99 ready to use, with a drop and water rating.
- No drop or water rating on a printed case. PETG case with a TPU gasket helps.
- Screen is 500 nits: readable in shade, hard in direct sun.
- Li-ion cells must not charge below 0 C. Charge indoors.
- Touch screen won't work with most work gloves.
- About 700 to 800 g. About 8 hours per charge (estimate, about 60 Wh pack, 6 to 7 W draw).
- LTE needs a data SIM; data use is tiny (a few MB a day).
- The scan engine's trigger is a button on the module. The case needs a plunger
  over it, or a switch wired across it. Not yet tested on a Ford label.

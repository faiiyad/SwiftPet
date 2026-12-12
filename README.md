# SwiftPet

<p align="center">
  <img src="Assets/AppIcon.png" alt="SwiftPet app icon" width="420">
</p>

A standalone macOS desktop pet that plays your downloaded Codex characters. ChatGPT does not need to be running. SwiftPet has no network, account, or agent features.

## Build and run

Requires macOS 15 or later and the Xcode command line tools.

```sh
sh build.sh
open build/SwiftPet.app
```

The pet appears near the lower right of the screen. Click it to wave, or drag it to move it. Use the menu bar smiley to switch characters, play animations, choose Mini (42%) or Normal (60%) size, view RAM usage, or exit. SwiftPet remembers your selected character and size.

## Characters

Character artwork is not bundled. Put each character's `pet.json` and `spritesheet.webp` in its own folder under `~/.codex/pets/`. SwiftPet supports both 9-row and 17-row Codex sprite sheets. Restart the app after adding a character.

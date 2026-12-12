# SwiftPet

A small, standalone macOS menu bar pet. It reads downloaded Codex characters from `~/.codex/pets`; ChatGPT does not need to be running. No network, account, or agent features are included.

## Build and run

Requires macOS 15 or later and the Xcode command line tools.

```sh
sh build.sh
open build/SwiftPet.app
```

The pet sits near the lower right of the screen. Click it to wave or drag it in any direction to reposition it. The menu bar paw lets you switch downloaded characters, play every animation in a character's sheet, choose Mini (42%) or Normal (60%) size, view current resident RAM, and exit. The selected character and size are restored at launch; Normal is the default size.

The app accepts the installed 9-row sprite sheets and the newer 17-row sheets with gaze and directional runs. It does not bundle character artwork, so `~/.codex/pets` must contain at least one valid `pet.json` and `spritesheet.webp` pair. Downloaded characters are read at launch; restart SwiftPet after adding a new one.

## Performance

The release app bundle is 128 KB on the development Mac. A prior running sample measured 73 MB resident RAM and 0.4% CPU at idle. Startup time and worst-case CPU were not measured. The requested **under 20 MB RAM**, **under 0.5% CPU worst case**, and **under 200 ms startup worst case** targets are not verified; the observed RAM already exceeds its target. AppKit, image decoding, macOS version, and the selected sheet affect those figures.

# optimize-photos

Shrinks a folder of photos for the web without visible quality loss. Point it at
a folder and it writes smaller copies to a sibling `<folder> (optimized)` folder.
The originals are never touched.

```
OUT="trip (optimized)" optimize-photos.sh trip
```

Photos are resized so the longest side is at most 2560px (smaller ones are never
upscaled) and saved as JPEG at quality 85. The colour profile is kept. JPG, HEIC
and TIFF come out as `.jpg`, PNG stays PNG. If re-saving a file would make it
bigger, the original is copied instead. On a real 63-photo album this took
664 MB down to 62 MB.

Override the defaults with `MAX`, `QUALITY` and `OUT` environment variables.

It runs on macOS only, using the built-in `sips`. GPS location is stripped only
when `exiftool` is installed (`brew install exiftool`).

See [`SKILL.md`](./SKILL.md) for how the agent runs and verifies it.

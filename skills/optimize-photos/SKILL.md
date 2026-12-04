---
name: optimize-photos
description: Shrink photo file sizes for the web while keeping visible quality (resize to 2560px max, JPEG quality 85, colour profile kept, originals untouched). Use when the user wants to optimize, compress, shrink, or convert photos or a photo folder (JPG, HEIC, PNG, TIFF), e.g. before uploading an album.
---

# Optimize photos

The script is `optimize-photos.sh` next to this file. It runs on macOS only and uses the built-in `sips`.

## Steps

1. **Find the folder.** If the path the user gives doesn't exist, search for it (`find ~/Pictures -maxdepth 3 -iname '*name*'`). Lightroom exports often sit under `~/Pictures/Adobe Lightroom/`. Then tell the user the file count and total size.
2. **Pick the output folder.** By default, write to a sibling folder named `<folder> (optimized)`. Never write into the source folder and never overwrite originals unless the user asks you to.
3. **Run the script.** Large folders can take a few minutes, so give it a long timeout:
   ```bash
   OUT="<parent>/<folder> (optimized)" <skill-dir>/optimize-photos.sh "<folder>"
   ```
   Settings are environment variables:
   - `MAX`: longest side in px (default 2560, never upscales)
   - `QUALITY`: JPEG quality 0-100 (default 85)
   - `OUT`: the output folder
4. **Verify.** Check that the output has as many files as the source. Then compare one photo before and after with `sips -g pixelWidth -g pixelHeight -g profile <file>`. The colour profile should be the same in both.
5. **Report back in plain words.** Give the total size before and after, say where the files are, and suggest opening a couple to compare against the originals.

## Things to know

- JPG, HEIC and TIFF come out as `.jpg`. PNG stays PNG.
- If re-saving a file would make it bigger, the script copies the original instead.
- The script only strips GPS location when `exiftool` is installed. If it isn't installed and the photos are going public, warn the user and suggest `brew install exiftool`.
- Output files keep their original names. Two files with the same name in different subfolders overwrite each other in the output folder. If you see duplicate names, mention it.

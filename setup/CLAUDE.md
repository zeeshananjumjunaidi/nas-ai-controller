# Media Studio

This repo holds the SOURCE for Zeeshan's YouTube videos. Finished videos go to the NAS share at `/videos`. Do not put rendered media in git.

## Channels

| Folder | Channel | Format | Length |
|---|---|---|---|
| `working-model` | Working Model (@working-model) | 16:9, 1920x1080, 30 fps | Up to 5 min |
| `story-studio` | Story Studio | YouTube Shorts, 9:16, 1080x1920, 30 fps | Under 60 s unless asked |

Style for both: premium 2D animation, clean and easy to absorb. No generic "AI slop" look. No dark + amber or black + lime color schemes. Each channel keeps its own look in `channels/<channel>/brand/`. Read it before you make a video.

Working Model videos come in series. Story Studio covers strange and surprising real science and history. No pseudoscience.

## Where things go

Source (in git):
```
channels/<channel>/series/<series-slug>/<NN>-<video-slug>/
  script.md        narration script with scene markers
  scenes/          animation source (HTML/JS, Python, etc.)
  assets/          small images, SVGs, fonts (no large media)
```

Output (NOT in git), on the NAS share:
```
/videos/<channel>/01-drafts/<YYYY-MM-DD>_<video-slug>/     work in progress
/videos/<channel>/02-ready/<YYYY-MM-DD>_<video-slug>/      ready to upload
/videos/<channel>/03-uploaded/<YYYY-MM-DD>_<video-slug>/   already on YouTube
/videos/_inbox/                                           videos Zeeshan made before; sort these
```

A folder in `02-ready` must contain exactly:
- `video.mp4`
- `thumbnail.png` (1280x720 for 16:9; for Shorts, a 1080x1920 frame)
- `upload.md` (copy `tools/upload-template.md` and fill it in)
- `captions.srt`

Move a folder to `03-uploaded` only when Zeeshan says it is uploaded. Then add the URL to its `upload.md`.

## Sorting the inbox

For each file in `/videos/_inbox`:
1. Run `ffprobe` to get size, length and aspect ratio.
2. Pick the channel (9:16 = story-studio, 16:9 = working-model). Ask if not clear.
3. Make a dated folder, move the file in as `video.mp4`, and write a draft `upload.md`.
4. Put it in `02-ready` if it is finished, `03-uploaded` if Zeeshan says it is already on YouTube.
5. Move files. Never delete originals.

## Render settings

Use ffmpeg for the final encode:
```
-c:v libx264 -preset veryfast -crf 18 -pix_fmt yuv420p -r 30
-c:a aac -b:a 192k -ar 48000
-movflags +faststart
```
Normalize audio to -14 LUFS (`loudnorm=I=-14:TP=-1.5:LRA=11`).

The NAS has a low-power Intel CPU and no GPU. Render frames with headless Chromium (`/usr/bin/chromium`) or Python, then encode with ffmpeg. Use `nice -n 10` for long renders so the NAS stays usable. Keep temp frames in `/workspace/tmp`, and remove them after the encode.

## Git

- Commit source after each video: `git add -A && git commit -m "<channel>: <video-slug>" && git push`.
- Never commit `.mp4`, `.wav` or other large media. `.gitignore` blocks them.
- Pull before you start work: `git pull`.

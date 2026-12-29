# Finder Video Compressor

Right-click a video in Finder on macOS and compress it to fit under 5, 10 or 20 MB. Handy for Discord's free upload limit, email and chat apps.

It adds three Quick Actions, **Compress to 5mb**, **Compress to 10mb** and **Compress to 20mb**, which re-encode to AV1 with [ffmpeg](https://ffmpeg.org).

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/pstdevbg/finder-video-compressor/main/install.sh | bash
```

Or from a clone:

```sh
git clone https://github.com/pstdevbg/finder-video-compressor.git
cd finder-video-compressor
./install.sh
```

The installer needs no `sudo`. If ffmpeg is missing, it installs it with [Homebrew](https://brew.sh).

If the actions don't show up, turn them on in System Settings → Keyboard → Keyboard Shortcuts → Services.

### Other sizes

```sh
./install.sh 8 25 50
```

This replaces the sizes installed before.

## What it does

- Saves the result next to the original, as `name (10MB).mp4`. The original is never modified.
- Picks the bitrate from the video's length, and lowers resolution and frame rate only when the bitrate is too low for full size.
- Tries again at a lower bitrate if the result is over the limit.
- Skips videos that already fit.
- Removes metadata such as GPS location.
- Shows a notification when it starts, finishes or fails.

## Limits

- Longest video with sound: about 5 minutes for 5 MB, 10 minutes for 10 MB, 20 minutes for 20 MB.
- Results can land well under the limit, because AV1 is encoded in one pass.
- Older devices without AV1 support can't play the result.
- Only the first audio track is kept, and subtitles are dropped.

## Command line

```sh
~/.local/bin/compress-to-mb 50 video.mov
```

## Uninstall

From a clone, run `./uninstall.sh`. Or:

```sh
curl -fsSL https://raw.githubusercontent.com/pstdevbg/finder-video-compressor/main/uninstall.sh | bash
```

## License

[MIT](LICENSE)

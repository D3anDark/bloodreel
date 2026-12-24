<div align="center">

<img src="packaging/icon-512.png" width="128" alt="">

# Bloodreel

A small video player written in [Blood](https://github.com/anomalyco/blood), on top of libmpv.

[Download](#download) · [Use](#use) · [Benchmarks](#benchmarks) · [Build](#build) · [Details](docs/details.md)

</div>

> [!WARNING]
> **This is only a test build.** It exists to check how the Blood language, itself pre-alpha, works in
> a real program. For everyday use, take [mpv](https://mpv.io).

![The six looks](screenshots/looks.jpg)

*Top: Blood, the default look, after [the site of the language](https://blood-lang.org): playing, its
menu, and the empty window in December. Then Clean, Compact, Minimal, Cozy and Retro.*

libmpv plays the video. The controls, menus and settings are written in Blood. That tests calling a C
library, drawing a user interface over the video, reading and saving settings, and building the same
code for several systems.

## Download

Take the file for your system from the newest entry under [**Releases**](../../releases).

| System | File | Needs |
|---|---|---|
| Linux | `bloodreel-x86_64.AppImage` | glibc 2.39 or newer, like Ubuntu 24.04 or Debian 13 |
| Windows | `bloodreel-windows-x64.zip` | Windows 10 or 11 |
| macOS | `bloodreel-arm64.dmg` | macOS 15, Apple silicon |

The packages are not signed, so Windows and macOS will warn. [More about each package](docs/details.md#packages)

From `v0.0.2` on, Bloodreel updates itself: it looks for a new release once a day, says when one is
ready, and restarts into it at the press of a button. [How that works, and how to turn it off](docs/details.md#updates)

## Use

Open a file, or start the player without one and drop a video into the window. Move the pointer to
see the controls.

| Key | Action |
|---|---|
| `Space` | pause |
| arrows | seek |
| `m` | mute |
| `f` | full screen |
| `q` | quit |

Other keys work as in mpv, except [`DEL`](docs/details.md#differences-from-mpv). The gear changes the look, the colors and the subtitles; everything else
is in one commented file, [`look.conf`](docs/details.md#changing-the-look).

## Benchmarks

**In practice a tie.** Both decode and draw with the same libmpv; only the controls differ. The default
look costs about 2% more than mpv while its controls are on the screen, and nothing once they hide.

| | mpv | Bloodreel |
|---|---|---|
| CPU work, controls hidden | 1860 | 1850 |
| CPU work, controls visible | 2030 | 2071 |
| Memory | 425 MB | 412 MB |
| Start, first frame and exit | 2306 ms | 2292 ms |
| Dropped frames | 0 | 0 |

CPU work is in million instructions per second; lower is better. The differences in memory and start
time are within the noise. One machine, a 1080p clip at 60 fps.
[All numbers and the setup](docs/details.md#benchmarks)

![mpv on the left, Bloodreel on the right](screenshots/mpv-vs-bloodreel.jpg)
*Left: mpv. Right: Bloodreel.*

## Build

You need Blood 0.0.19, Clang and LLD 16 or newer, and libmpv
([packages for each system](docs/details.md#building)).

```sh
blood test
blood build app.main -o bloodreel
./bloodreel film.mkv
```

## What was tested

| System | Plays | Controls |
|---|---|---|
| Fedora 45 | yes | yes |
| Ubuntu 24.04, Debian 12 and 13, Arch | yes, in containers | yes, in containers |
| Alpine 3.24 | yes, in a container without a window | not tested |
| Windows x64 | yes, on Windows Server 2025 | in Wine only |
| macOS 15, ARM | yes, in a virtual machine | drawn, never clicked |

Known limits:

- Some of mpv's command line is missing, for example `--list-options`.
- After SIGINT or SIGTERM the exit status is 0.
- There is no support.

[All differences from mpv](docs/details.md#differences-from-mpv)

## License

[MIT](LICENSE) for the code of this repository. The packages also hold libmpv, FFmpeg and other
libraries under the LGPL and GPL: [packaging/NOTICE.txt](packaging/NOTICE.txt).

The picture in the screenshots is the KDE wallpaper "Mountain" by Andy Betts,
[CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/); the screenshots are under the same license.

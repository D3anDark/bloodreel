<div align="center">

<img src="packaging/icon-512.png" width="128" alt="">

# blood-mpv

A small video player written in [Blood](https://github.com/anomalyco/blood), on top of libmpv.

[Download](#download) · [Use](#use) · [Benchmarks](#benchmarks) · [Build](#build) · [Details](docs/details.md)

</div>

> [!WARNING]
> **This is only a test build.** It exists to check how the Blood language, itself pre-alpha, works in
> a real program. For everyday use, take [mpv](https://mpv.io).

![The five looks](screenshots/looks.jpg)

*Five looks: Default, Compact, Minimal, Cozy and Retro.*

libmpv plays the video. The controls, menus and settings are written in Blood. That tests calling a C
library, drawing a user interface over the video, reading and saving settings, and building the same
code for several systems.

## Download

Open the newest green run under [**Actions**](../../actions/workflows/build.yml) and scroll down to
*Artifacts*. You have to be signed in to GitHub, which keeps the files for 30 days.

| System | File | Needs |
|---|---|---|
| Linux | `blood-mpv-x86_64.AppImage` | glibc 2.39 or newer, like Ubuntu 24.04 or Debian 13 |
| Windows | `blood-mpv-windows-x64` | Windows 10 or 11 |
| macOS | `blood-mpv-arm64.dmg` | macOS 15, Apple silicon |

The packages are not signed, so Windows and macOS will warn. [More about each package](docs/details.md#packages)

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

**In practice a tie.** Both decode and draw with the same libmpv; only the controls differ.

| | mpv | blood-mpv |
|---|---|---|
| CPU work, controls hidden | 1858 | 1847 |
| CPU work, controls visible | 2029 | 2017 |
| Memory | 413 MB | 410 MB |
| Start, first frame and exit | 1650 ms | 1670 ms |
| Dropped frames | 0 | 0 |

CPU work is in million instructions per second; lower is better. The differences in memory and start
time are within the noise. One machine, a 1080p clip at 60 fps.
[All numbers and the setup](docs/details.md#benchmarks)

![mpv on the left, blood-mpv on the right](screenshots/mpv-vs-blood-mpv.jpg)
*Left: mpv. Right: blood-mpv.*

## Build

You need Blood 0.0.19, Clang and LLD 16 or newer, and libmpv
([packages for each system](docs/details.md#building)).

```sh
blood test
blood build app.main -o blood-mpv
./blood-mpv film.mkv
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

- Some of mpv's command line is missing, for example `--version` and `--list-options`.
- After SIGINT or SIGTERM the exit status is 0.
- There are no releases and there is no support.

[All differences from mpv](docs/details.md#differences-from-mpv)

## License

[MIT](LICENSE) for the code of this repository. The packages also hold libmpv, FFmpeg and other
libraries under the LGPL and GPL: [packaging/NOTICE.txt](packaging/NOTICE.txt).

The picture in the screenshots is the KDE wallpaper "Mountain" by Andy Betts,
[CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/); the screenshots are under the same license.

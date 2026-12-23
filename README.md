# blood-mpv

> **This is only a test build.** It exists to check how the
> [Blood](https://github.com/anomalyco/blood) language works in a real program. It is not a finished
> player and not a replacement for mpv. For everyday use, take [mpv](https://mpv.io).

A small video player written in Blood 0.0.19, which is itself pre-alpha. libmpv does the playback;
the controls, menus and settings are written in Blood.

![The five looks](screenshots/looks.jpg)

## What it tests

- calling a C library (libmpv) from Blood
- a user interface with menus, drawn over the video
- reading and saving settings
- building the same code for several systems

## Benchmarks

Blood was enough to write the whole player, and in practice it ties with mpv: decoding and drawing are
the same code (libmpv) in both, only the controller differs.

| | mpv | `mpv --osc=no` | blood-mpv | blood-mpv, Retro |
|---|---|---|---|---|
| Million instructions/s, controls hidden | 1858 | 1846 | 1847 | 1846 |
| Million instructions/s, pointer moving, controls visible | 2029 | 1862 | 2017 | 2095 |
| Million instructions/s, paused | 0.0 | 0.0 | 0.0 | 0.0 |
| Memory (Pss), MB | 413 | 397 | 410 | 405 |
| Dropped frames | 0 | 0 | 0 | 0 |
| Start, first frame and exit, no window, ms | 634 | 619 | 616 | |
| The same with a window, ms | 1650 | 1642 | 1670 | |
| Program, MB | 3.11 | 3.11 | 0.72 + 3.10 libmpv | |

Memory varied by up to 15 MB and the windowed start by over 180 ms between runs of the same program, so
the differences in those two rows are within the noise.

Setup: mpv 0.41.0 and the same libmpv on Fedora 45 (i5-13400F, RTX 4060 Ti), `--no-config`, a 1080p clip
at 60 fps in full screen, software decoding, `gpu-next` on Vulkan. Medians of four runs, start times of
twenty, order rotated. One machine only.

![mpv on the left, blood-mpv on the right](screenshots/mpv-vs-blood-mpv.jpg)

## Try it

**Ready-made:** the newest green run under [Actions](../../actions/workflows/build.yml) has an AppImage,
a Windows folder with the exe, and a dmg. GitHub keeps them for 30 days and wants you signed in.
[What to know about each](docs/details.md#packages)

**From source:** you need Blood 0.0.19, Clang and LLD 16 or newer, and libmpv
([packages for each system](docs/details.md#building)).

    blood test
    blood build app.main -o blood-mpv
    ./blood-mpv film.mkv

Without a file it opens a window and waits for one to be dropped. Move the pointer to see the controls. The gear changes the look and the subtitles. Keys are mpv's:
space pauses, the arrows seek, `f` is full screen, `q` quits.

## What works

| System | State |
|---|---|
| Fedora 45 | tested, with windows |
| Debian 12 and 13, Ubuntu 24.04, Arch | tested in containers |
| Alpine 3.24 | tested in a container, without a window |
| Windows x64 | controls tested in Wine; on Windows Server 2025 only that it plays and draws |
| macOS 15, ARM | only that it plays and draws, in a virtual machine |

## Known limits

- Some of mpv's command line is missing, for example `--version` and `--list-options`.
- After SIGINT or SIGTERM the exit status is 0.
- No releases, no support. The packages are not signed.

Settings, `look.conf` and all differences from mpv: [docs/details.md](docs/details.md).

## License

[MIT](LICENSE) for the code of this repository. The packages also hold libmpv, FFmpeg and other
libraries under the LGPL and GPL: [packaging/NOTICE.txt](packaging/NOTICE.txt).

The picture in the screenshots is the KDE wallpaper "Mountain" by Andy Betts,
[CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/); the screenshots are under the same license.

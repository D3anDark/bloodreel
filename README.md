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

## Result

Blood was enough to write the whole player. Compared with mpv 0.41.0 on one Fedora machine:

| | mpv | blood-mpv |
|---|---|---|
| Dropped frames | 0 | 0 |
| Million instructions/s while playing | 1858 | 1847 |
| Memory, MB | 413 | 410 |
| Start with a window, ms | 1650 | 1670 |

In practice a tie: both use the same playback engine. [How it was measured](docs/details.md#measured-against-mpv)

## Try it

You need Blood 0.0.19, Clang and LLD 16 or newer, and libmpv
([packages for each system](docs/details.md#building)).

    blood test
    blood build app.main -o blood-mpv
    ./blood-mpv film.mkv

Move the pointer to see the controls. The gear changes the look and the subtitles. Keys are mpv's:
space pauses, the arrows seek, `f` is full screen, `q` quits.

## What works

| System | State |
|---|---|
| Fedora 45 | tested, with windows |
| Debian 12 and 13, Ubuntu 24.04, Arch | tested in containers |
| Alpine 3.24 | tested in a container, without a window |
| Windows x64 | tested in Wine only |
| macOS, ARM | never run |

## Known limits

- Some of mpv's command line is missing, for example `--version` and `--list-options`.
- After SIGINT or SIGTERM the exit status is 0.
- No releases, no support.

Settings, `look.conf` and all differences from mpv: [docs/details.md](docs/details.md).

The picture in the screenshots is the KDE wallpaper "Mountain" by Andy Betts,
[CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/); the screenshots are under the same license.

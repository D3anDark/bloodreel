# Bloodreel in detail

Back to the [README](../README.md).

## Changing the look

**In the player:** the gear. Six ready-made looks (Blood, Clean, Compact, Minimal, Cozy, Retro), size
and color of the controls; size, color, background and weight of the subtitles. What you choose is
saved.

![The menu in each look](../screenshots/menus.jpg)

**By hand:** `look.conf`, one commented file with every setting. "More settings in look.conf" in the
same menu creates and opens it. A running player shows a saved change within a second. Menu and file
are the same settings; the menu keeps your comments and other lines.

| System | File |
|---|---|
| Linux, macOS | `~/.config/bloodreel/look.conf` (or below `$XDG_CONFIG_HOME`) |
| Windows | `%APPDATA%\bloodreel\look.conf` |

A light look, for example:

    ui-panel=F2FFFFFF
    ui-shade=E6FFFFFF
    ui-text=1C1C20
    ui-accent=3B82F6

| Name | Meaning | Default |
|---|---|---|
| `ui-style` | `blood`, `clean`, `compact`, `minimal`, `cozy`, `retro` | `blood` |
| `ui-accent`, `ui-text`, `ui-panel`, `ui-shade` | colors, `RRGGBB` or `AARRGGBB` | |
| `ui-scale` | size, 0.5 to 3 | 1 |
| `ui-round` | corners, 0 (square) to 2 | 0 |
| `ui-line`, `ui-rows` | thickness of the seek line; above (2) or between (1) the buttons | 10, 2 |
| `ui-bevel` | raised and sunken edges, as in Retro | no |
| `ui-stamp` | flat surfaces, hatched lines and torn stamps, as in Blood; `ui-bevel` wins over it | yes |
| `ui-font` | font of the controls | Noto Sans Mono; Windows: Consolas; macOS: Menlo |
| `ui-hide-delay`, `ui-fade` | seconds until the controls hide, and to fade | 1.5, 0.22 |
| `ui-visibility` | `auto`, `always`, `never` | auto |
| `ui-hide` | buttons to leave out, like `previous+next` | none |
| `ui-hat` | the Santa hat on the logo of the empty window: `auto` (all of December), `yes`, `no` | auto |
| `ui-update` | look for a [new version](#updates) once a day: `yes`, `no` | yes |
| `sub-*`, `osd-*` | any mpv option: font, size, position, colors, box | |

The defaults are those of Blood; every other look brings its own. Up to `v0.0.3` the default was the
look that is now called Clean, and a file that says `ui-style=default` now gets Blood.

All of them work on the command line too (`--ui-scale=1.3`) and win over the file there; a name that adds to a list,
like `--vf-append`, adds to the file's list. A value of
`ui-*` cannot hold a comma. `look.conf` sets whole values: names that change a list, like
`sub-file-paths-append`, belong in `mpv.conf`. `mpv.conf` and `input.conf` in the same directory
work as in mpv. `--config-dir=DIR` uses another directory, `--no-config` none.

## Building

Needs Blood 0.0.19, Clang and LLD 16 or newer (`clang-16 lld-16` on Debian 12, with
`/usr/lib/llvm-16/bin` in `PATH`) and libmpv 2 (mpv 0.35 or newer).

| System | libmpv |
|---|---|
| Fedora | `dnf install mpv-devel` |
| Debian 12+, Ubuntu 24.04+ | `apt install libmpv-dev` |
| Arch | `pacman -S mpv` |
| macOS 15+ | `brew install mpv`, then `export LIBRARY_PATH="$(brew --prefix)/lib"` |

    blood test
    blood build app.main -o bloodreel

If libmpv lies outside the system's directories, name its directory in `LIBRARY_PATH` to build and in
`LD_LIBRARY_PATH` to run, and test with `blood test --engine vm`. `BLOOD_CPU=generic` builds for
processors without AVX2.

**Alpine (musl):** Blood links musl programs only statically, and libmpv is a shared library. Emit
the IR on another Linux and link on Alpine (`apk add clang lld musl-dev gcc mpv-dev`):

    blood build app.main --target x86_64-unknown-linux-musl --emit ir -o ir
    cd ir && mkdir obj
    for f in *.ll; do clang -c $(sed -n 's/^cflags: //p' MANIFEST.txt) "$f" -o "obj/$f.o"; done
    clang -fuse-ld=lld -Wl,--gc-sections -o bloodreel obj/*.o -lmpv -lm

**Windows 10/11 x64:** set Blood up as in its `docs/windows-bootstrap.md`. The linker looks for
`mpv.lib`: copy `libmpv.dll.a` of a libmpv development archive to that name and put its directory in
`LIB`; `libmpv-2.dll` goes next to the program.

## Packages

`.github/workflows/build.yml` builds all three on every push that changes more than text; GitHub
keeps those for 30 days under [Actions](../../../actions/workflows/build.yml), signed in only. A pushed tag
like `v0.0.1` also puts them under [Releases](../../../releases).

| File | Needs | libmpv inside |
|---|---|---|
| `bloodreel-x86_64.AppImage` | a Linux desktop with glibc 2.39 or newer (Ubuntu 24.04, Debian 13, Fedora 40) | 0.37.0, Ubuntu's |
| `bloodreel-windows-x64.zip` | Windows 10 or 11. Keep `libmpv-2.dll` next to the exe | 0.42.0, mpv's own LGPL build |
| `bloodreel-arm64.dmg` | macOS 15 on Apple silicon | Homebrew's current one |

On Windows `bloodreel.exe` opens no console; `bloodreel.com` is the same program for the terminal.

Neither the exe nor the app is signed by a known developer. SmartScreen and Gatekeeper will warn; on
macOS allow the app in System Settings, Privacy & Security.

## Updates

The program you installed never changes. It is a host: at each start it looks whether a newer version
lies in its own directory, and hands over to that one.

| System | Newer versions |
|---|---|
| Linux | `~/.local/share/bloodreel` (or below `$XDG_DATA_HOME`) |
| Windows | `%LOCALAPPDATA%\bloodreel` |
| macOS | `~/Library/Application Support/bloodreel` |

Once a day, after ten seconds of running, the player asks GitHub for the list of releases, in the
background. A newer package is downloaded, compared with the SHA-256 that GitHub gives for it, unpacked
and started once without a window. Only then is it used, from the next start on. The playing video is
never interrupted: the player says that the version is ready, and shows a button for it in the controller.

- The button restarts the player into the new version. The files, the place in the playing one, full
  screen and pause stay. A player started from a terminal is no longer tied to it after that.
- `Check for updates`, the last line of the Appearance menu, looks at once and says how it goes. The version that runs is beside it.

- `bloodreel --update` does it now and says what happened. `bloodreel --version` shows what runs.
- `ui-update=no` in `look.conf` turns the daily look off. `--no-config` never updates. A version that
  is there already is used in both cases; delete the directory to go back to the installed one.
- A version that ends by a crash or a signal in its first ten seconds is skipped for a day; the one
  before it runs instead. For that the last two stay, about 95 MB each on Linux.
- The packages are not signed. The check protects against a damaged download, not against somebody who
  controls the releases of this repository.
- On Windows the installed program stays in memory, waiting, while the newer one runs.
- `v0.0.1` cannot do this yet, and neither can a program you built yourself.

## Where it was run

| System | State |
|---|---|
| Fedora 45 (mpv 0.41.0) | all tests, pointer and screenshots |
| Debian 12 (0.35.1), Ubuntu 24.04 (0.37.0), Debian 13 (0.40.0), Arch (0.42.0) | containers: built there with these commands, all tests without a window, controls, menu, saving |
| Alpine 3.24 (0.41.0, musl) | container: all tests without a window |
| Windows x64 | Wine 11: exit codes, controls, menu, saving. Windows Server 2025 (GitHub): plays, window checked by eye. Nobody has clicked in it there |
| macOS 15, arm64 | GitHub's virtual machine: `blood test`, the app of the dmg plays, window checked by eye. Nobody has clicked in it. mpv and this player both crash in that machine's graphics driver unless `MVK_CONFIG_USE_MTLHEAP=0` is set; whether a real Mac needs that is unknown |
| Linux arm64, Windows arm64 | compiled to IR only. Never linked or run |

## Benchmarks

| | mpv | `mpv --osc=no` | Bloodreel | Bloodreel, Clean | Bloodreel, Retro |
|---|---|---|---|---|---|
| Million instructions/s, controls hidden | 1860 | 1847 | 1850 | 1849 | 1848 |
| Million instructions/s, pointer moving, controls visible | 2030 | 1860 | 2071 | 2018 | 2101 |
| Million instructions/s, paused | 0.0 | 0.0 | 0.0 | 0.0 | 0.0 |
| Memory (Pss), MB | 425 | 406 | 412 | 412 | 412 |
| Dropped frames | 0 | 0 | 0 | 0 | 0 |
| Start, first frame and exit, no window, ms | 672 | 652 | 657 | 653 | |
| The same with a window, ms | 2306 | 2337 | 2292 | 2354 | |
| Program, MB | 3.11 | 3.11 | 1.29 + 3.10 libmpv | | |

Memory varied by up to 39 MB and the windowed start by up to 1 s between runs of the same program, so
the differences in those two rows are within the noise.

Setup: mpv 0.41.0 and the same libmpv on Fedora 45 (i5-13400F, RTX 4060 Ti), `--no-config`, a 1080p clip
at 60 fps in full screen, software decoding, `gpu-next` on Vulkan. Medians of five runs, start times of
twenty, order rotated. One machine only.

## Differences from mpv

- The on-screen controller is this one (`--osc=no`). mpv's bar for seeks and volume is off
  (`--osd-bar=no`), messages are smaller and at the right, and texts use Noto Sans, on Windows
  Segoe UI and on macOS Helvetica Neue. `mpv.conf` and options change all of that.
- Options are written `--name=value`, `--name` or `--no-name`. The older `-name value`, and `--{`
  `--}`, `--list-options` and `--option=help` are not supported.
- With `--playlist=FILE` among the files, or a name that is `-`, is not UTF-8 or has a line break,
  the files are added one by one: `--shuffle` leaves their order, `--merge-files` may not join them,
  and a playlist counts as one entry for `--playlist-start`.
- SIGINT and SIGTERM end with status 0; mpv's is 4. A number after `quit` does not become the status.
- `--version` shows the version of Bloodreel, not of mpv.
- Bloodreel draws the title bar itself, except on macOS and X11. The window keeps its size when a
  file opens (`--auto-window-resize=no`, `--keepaspect-window=no`); mpv fits it to the video.
- The title bar moves the window, the picture does not. On Wayland the window resizes by its edges,
  which light up under the pointer; `--wayland-edge-pixels-pointer` sets how wide they are.
- mpv's `DEL` key changes the visibility of mpv's own controller. Here that is `ui-visibility`.
- `Q` stores what differs from `mpv.conf` and the command line. Options that come from `--profile` or
  `--include` count as different, so they are stored too, and a stored value wins over them. Options
  in `look.conf` are never stored, and neither are options of the command line that replace a value of
  `mpv.conf` or add to a list, even when a key changes them later.
- While the controls are visible they lift the subtitles. Quitting with `Q` at that moment does not
  store a height set with `r` and `R`.
- Picture subtitles (Blu-ray, DVD) follow the size but not the color, background or weight.
- Subtitles have the size, outline and `sub-ass-override=scale` of mpv 0.40 and newer on older
  versions as well.
- Before mpv 0.39 a subtitle background needs only `sub-back-color`; names with `sub-outline-` are
  translated to the `sub-border-` of that time.

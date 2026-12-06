# homebrew-calibration

Unofficial Homebrew formulae for the camera-calibration toolchain by Dima
Kogan, for macOS (Apple Silicon) and Homebrew on Linux:

- [vnlog](https://github.com/dkogan/vnlog): the text-table tools and libraries
- [mrgingham](https://github.com/dkogan/mrgingham): the chessboard corner finder
- [mrcal](https://github.com/dkogan/mrcal): the calibration solver and tools
- [libdogleg](https://github.com/dkogan/libdogleg): the optimizer mrcal uses
- [mrbuild](https://github.com/dkogan/mrbuild): the build system, needed only
  to build the others from source

Bottles are published for Apple Silicon Macs (macOS 15 and 26) and for
x86_64 and arm64 Linux; elsewhere the formulae build from source. The versions
and patches track the pins in
[calibration-containers](https://github.com/HarryWeppner/calibration-containers),
which builds the same tools as Podman images. Report bugs in the tools
upstream, and problems with the formulae here.

## Install

```sh
brew tap harryweppner/calibration
brew trust harryweppner/calibration
brew install mrgingham mrcal vnlog
```

Homebrew only loads formulae from taps you trust. It trusts the formulae you
name on the command line, but not their dependencies from the same tap, so
without `brew trust` installing `mrcal` fails on `vnlog`.

Or in a `Brewfile`, after running `brew trust` once:

```ruby
tap "harryweppner/calibration"
brew "mrgingham"
```

## Developing

```sh
brew tap harryweppner/calibration ~/Code/homebrew-calibration   # use this checkout
brew install --build-from-source harryweppner/calibration/NAME
brew test harryweppner/calibration/NAME
brew audit --strict harryweppner/calibration/NAME
```

Pull requests are built and tested by `brew test-bot` on macOS and Linux
(`.github/workflows/tests.yml`). To publish a pull request's bottles, run the
`brew pr-pull` workflow (`publish.yml`) with its number, or `brew pr-pull`
locally.

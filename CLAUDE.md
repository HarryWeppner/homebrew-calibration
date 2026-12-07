# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

A Homebrew tap (`harryweppner/calibration`) for Dima Kogan's camera-calibration
tools. Targets: macOS on Apple Silicon and Homebrew on Linux (x86_64, arm64).
Homebrew has no Intel-macOS OpenCV bottles, so Intel Macs are out of scope.
README.md is the user-facing doc.

## Plan

The goal (agreed with Dima, October 2026) was homebrew-core. Since
2026-12-06 the tap is the home instead: homebrew-core declined (phase 3). Its
five formulae, in dependency order:

1. **mrbuild**: the build system, needed at build time by all the others.
2. **libdogleg**: needs `suite-sparse`.
3. **vnlog**: Perl tools, the C library `libvnlog`, and Perl and Python modules.
4. **mrgingham**: needs OpenCV.
5. **mrcal**: the C library, the Python package and the `mrcal-*` tools.

The next step is upstream's: ask Dima whether the tap should move to his
account, so that mrcal's docs can point Mac users at it next to the pip
wheels (see Conventions for the migration).

A formula is done when:

- `brew install --build-from-source` succeeds;
- `brew test` and `brew audit --strict --online` pass;
- `brew linkage --test --strict` is clean;
- `brew test-bot` passes in CI on macOS 15 and 26 and on x86_64 and arm64 Linux.

Keep the `test do` blocks quick. Upstream's full test suites belong in the
build, if anywhere: mrcal's `test-nosampling` is far too slow for `test do`.

Phases:

1. **Upstream fixes and releases.** homebrew-core forbids downstream-only
   patches and builds only from tags. Done on 2026-11-03: every fix the tap
   carried is in a release, and the tap built all five from release
   tarballs with no patches and no mrbuild workarounds.
   - mrbuild v1.22 (= master 1cf4d70): macOS names 3c964ff, Linux rpaths
     8a5c059, native-is-not-cross 252b31d and e92a044, numpy fallback
     17414c2, module path eeba340, no `private` bac23f8 (#12), and
     cross-builds driven by `dpkg-buildpackage`'s `DEB_*` (#11 and #13
     closed). The reply on #13 with the 2026-10-24 re-check was never
     posted, and v1.22 made it moot.
   - libdogleg v0.18 works. #4 (licence version) is merged but untagged;
     a new tag is optional.
   - vnlog v1.45 takes `all` from List::Util (f8c55a6, after #12), so the
     formula has no List::MoreUtils.
   - mrgingham v1.29 has the OpenCV 5 support (v1.28 doesn't build against
     Homebrew's OpenCV 5).
   - mrcal v2.5.3 (2026-11-03, = `release-2.5` 0cb3581a), a packaging
     release from `release-2.5`: #61 and #65, Dima's version of #68
     (49539dd0), #67, and #69 (#60 for `release-2.5`, cherry-picked). Base
     any new mrcal PRs on `release-2.5`; master will become 3.0 and has
     half-done work.
   - Tap PR #4 (check only) proved the unpatched set before the tag: run
     41473835339 on 0cb3581a, green on all four platforms. Close it once
     the `release-tags` PR lands.
   - Follow-up: `mrcal-stereo --viz
     stereo` (pyfltk and GL_image_display). It works on Linux in a
     prototype; pyfltk 1.4.5.0 doesn't build with SWIG 4.5, and
     GL_image_display needs `-lstb` and `-lX11` fixes and probably an
     OpenGL 3.3 core context on macOS. Reported to Dima on 2026-11-03.
2. **The tap.** Release tarballs, CI on the full matrix. Five formulae until
   2026-12-05; three from tap PR #8 (mrbuild bundled as a resource in vnlog,
   mrgingham and mrcal, libdogleg vendored in mrcal, to clear homebrew-core's
   notability bar); five again from tap PR #10 (2026-12-06), once
   homebrew-core was off the table. `brew audit --strict --online` passes,
   and `brew update-python-resources` runs on mrgingham and mrcal. The tap's
   audit doesn't check notability.
3. **homebrew-core: declined (2026-12-06).** What happened, in case it's
   tried again:
   - #323321 (all five in one PR, 2026-11-04): closed. SMillerDev asked for
     separate PRs.
   - #323674 (mrbuild 1.22, 2026-11-05): failed only the notability audit.
     SMillerDev dismissed the distribution packaging ("Debian, Debian,
     Debian…") and suggested a personal tap; requests for an exception went
     unanswered for a month. Harry closed it on 12-05.
   - #330006 (vnlog 1.45 with mrbuild bundled, plus `compatibility_version
     1` for mawk and moreutils, 2026-12-05): CI green on macOS 15, 26 and 27
     and both Linux architectures, notability audit included. botantony
     suggested two code changes (Homebrew's built-in `python3`, and
     `dep("python")`), applied in d037ef8ead5; inside an interpolation
     `dep(...)` fails `brew style` (Homebrew/SimpleInterpolation), so it goes
     in a variable. Then p-linnane, a Lead Maintainer and the author of the
     package acceptance policy, closed it: "As @SMillerDev mentioned in
     #323674, this would be better suited for your own tap. This is too
     much to maintain for a niche piece of software." Harry asked (12-06)
     what criteria would change that; watch for an answer.
   - The basis is the policy's "Maintainer discretion"
     (`docs/Package-Acceptance-Policy.md:70-74`): meeting the criteria
     "does not guarantee acceptance", and new submissions may be held to a
     higher standard for their maintenance cost. Notability is a floor.
   - Demand on 2026-12-06: no upstream issue asks for Homebrew. The only
     macOS contributors besides Harry are thatcomputerguy0101 (the January
     2026 port; on mrgingham#4 they said they didn't need packages) and
     andreyyudin (mrcal#66, Intel wheels). pypistats (mirrors excluded,
     CI included) gives mrcal's macOS wheel 133 downloads from 08-22 to
     12-05, 3.8% of the total; numpysane and gnuplotlib are about 12% macOS
     but have other dependents. That evidence, grown, is what could reopen
     homebrew-core.
   - If it's tried again: Harry submits (not Dima: the notability bar
     triples for the repo owner), discloses the AI use, and answers
     reviewers personally, per Homebrew's AI policy, so don't draft replies
     to maintainers. Non-maintainers may have one AI-assisted PR open at a
     time. Bundling recipe: tap commits 068d081, 64b5e8d and 8f4e3ca. The
     maintainer research (who approves new formulae, the tinyframe,
     dnswire and xwpe precedents, the stale workflow, stalled reviews) is
     in CLAUDE.md at c537fd0.
   - Homebrew details learned on the way, still useful:
     - `Resource#stage` ignores its target when given a block
       (`resource.rb:191-196`), so a staged tree is gone after the block.
     - `Pathname#install` moves symlinks with the system `mv`, which on
       this Fedora host fails across filesystems (`/var/tmp` to the
       Cellar) on the SELinux context, as an empty `RuntimeError`. Use
       `cp_r ..., dereference_root: false`.
     - `rewrite_shebang detected_perl_shebang` needs Perl as a runtime
       dependency ("formula does not depend on Perl" with only
       `uses_from_macos "perl" => :build`).
     - Every non-PyPI resource needs a `livecheck` (stb: `skip`), or
       `brew update-python-resources` refuses the formula; and the
       resources without one must be contiguous, with no comment between
       them, or it can't rewrite them. It then puts them in alphabetical
       order, and proposes pyyaml 6.0.4 for mrcal (not taken yet).
       `--print-only` returns before that check.
     - autoremove skips formulae it can't load (`utils/autoremove.rb`), so
       deleting a formula from the tap orphans its keg.
     - `brew audit --new` rejects a `revision`, and `compatibility_version
       1` must be added to a formula in the PR that gives it its first
       dependent.

Notability (30 forks, 30 watchers or 75 stars; 90/90/225 for self-submission;
the audit fails only if all three are short, and "watchers" is GitHub's
`subscribers_count`): mrcal 345 stars, 36 forks and 7 watchers (2026-12-06);
vnlog 179 stars, mrgingham 78, libdogleg 28 stars, 15 forks and 3 watchers,
mrbuild 15 stars, 4 forks and 2 watchers (2026-11-28). Repology lists
libdogleg and mrbuild only in Debian, Debian derivatives and the AUR; vnlog
is also in GNU Guix. GL_image_display (for `--viz stereo`) has 2 stars, 0
forks and 1 watcher (2026-11-03).

## Versions, patches and sources

Track the pins and patches in `~/Code/calibration-containers`, which builds the
same tools as Podman images:

- `sources.lock` holds the upstream URL and ref.
- `patches/NAME/*.patch` holds the fixes.
- `.cache/src/NAME/` holds exported, patched sources, handy for grepping.

The tap's versions in December 2026, all release tags:

| Source | Version | In the tap |
|---|---|---|
| mrbuild | v1.22 | formula, build dependency of the other four |
| libdogleg | v0.18 | formula, dependency of mrcal |
| vnlog | v1.45 | formula, dependency of mrgingham and mrcal |
| mrgingham | v1.29 | formula, dependency of mrcal |
| mrcal | v2.5.3 | formula |

A new mrbuild release is one formula bump; its dependents only see it when
they're next built. A libdogleg release that changes its ABI (`libdogleg.so.2`)
needs a mrcal `revision` too.

calibration-containers' pins date from October 2026 and are older.
Upstream's macOS wheel build is a working recipe for the macOS dependencies:
`mrcal/packaging/build-deps-{common,macos}.sh`.

## Findings that shape the formulae

- **mrbuild** is build-only Makefile fragments plus `make-pod-from-help`. Its
  formula installs them as Debian does, in `include/mrbuild` and `bin`, and
  rewrites the script's `#!/usr/bin/perl` with `detected_perl_shebang`. Each
  dependent symlinks them into `./mrbuild`, which every project's
  `choose_mrbuild.mk` checks first (newer ones also look in
  `$(HOMEBREW_PREFIX)/include/mrbuild`). From 2026-12-05 until the restore
  PR, each formula staged mrbuild's tarball as a `resource` there instead
  (phase 3), and had to rewrite the shebang itself with `inreplace`.
- **Install paths.** Pass mrbuild's `INSTALL_ROOT_*` and `DESTDIR` explicitly.
  The Linux defaults guess Debian or Fedora layouts (`USRLIB`).
  - Set `INSTALL_ROOT_PY3_MODULES`. mrbuild up to v1.21 took
    `PY3_MODULE_PATH` from `distutils`, which Python 3.12+ lacks; v1.22
    falls back to `sysconfig` (eeba340).
  - mrcal does `#include <dogleg.h>`, which superenv finds in the libdogleg
    formula's `include`. When libdogleg was vendored, mrcal installed it
    into a scratch `DESTDIR` (mrbuild's install rewrites rpaths and renames
    `__colon__` under all of `DESTDIR`, and refuses an empty one), copied
    the library into `libexec/lib`, and passed `-I`, `-L` and `-Wl,-rpath`
    by hand; an installed libdogleg keg's header in the prefix hid a
    missing `-I` then.
  - Pass `VERSION=#{version}`: mrbuild reads the version from git or
    `debian/changelog`, and a release tarball has neither.
  - Pass `USE_DEBIAN_PATHS=` (empty). It stops mrbuild calling
    `dpkg-architecture` on Ubuntu, and it moves manpages into `manN/`.
- **Python extensions.** Pass `PYTHON_VERSION_FOR_EXTENSIONS=3.15`.
  mrbuild up to v1.21 also needed `DEB_HOST_MULTIARCH=`,
  `DEB_HOST_GNU_TYPE=` and `_INCLUDENUMPY_FROM_PYTHON=1` on hosts with
  `dpkg-architecture` (Ubuntu, this Fedora host), which it took for a Debian
  cross-build. v1.22 needs none: native builds are native (252b31d), numpy
  falls back to Python (17414c2), and tools are unprefixed unless
  cross-building (e92a044).
- **Linux rpaths.** mrbuild up to v1.21 ran `chrpath -d` at install when
  `chrpath` exists, which deleted Homebrew's RPATH too, and the libraries
  then loaded the host's `/lib64/libcholmod.so` (`brew linkage --test`:
  "Unwanted system libraries"). v1.22 strips only its own `$ORIGIN` entries
  (8a5c059), reading the RPATH with plain `objdump` in native builds
  (e92a044). CI's images have no `chrpath`, so only a local build here
  shows this.
- **macOS library names.** mrbuild up to v1.21 named macOS libraries
  Linux-style (`libxxx.dylib.ABI`), which `brew audit` rejects as
  non-libraries. v1.22 (3c964ff) builds `libxxx.ABI.TAIL.dylib` with install
  name `libxxx.ABI.dylib`; mrcal needs #65 (`$(call
  MRBUILD_LIBSO_ABI,libmrcal)`, in 2.5.3) to build with it.
- **GNU make on macOS** is 3.81. vnlog's `define VAR =` needs 3.82, as did
  mrbuild's `private` (2b9f5f3) until #12 removed it. To test make 3.81 on
  Linux, build it from the GNU tarball with `CFLAGS="-O2 -std=gnu89
  -D__alloca=alloca -Dbsd_signal=signal -D__stat=stat -Wno-error
  -Wno-implicit-function-declaration -Wno-incompatible-pointer-types
  -Wno-int-conversion"`; it reproduces macOS's `private` error.
- **GNU getopt.** `mrgingham-rotate-corners` and `mrcal-rotate-corners` parse
  options with GNU `getopt -l`. macOS's BSD getopt has no long options, so
  mrgingham depends on `gnu-getopt` on macOS and points the script at it;
  without it, its manpage generation fails. mrcal 2.5.x has no
  `mrcal-rotate-corners`, so mrcal doesn't need this (master does).
- **macOS rpaths.** mrbuild names macOS libraries `@rpath/libfoo.N.dylib`,
  links with `@loader_path` rpaths, and deletes every `@loader_path` rpath at
  install (`Makefile.common.footer`), so installed binaries and extensions
  can't find their libraries. The mrgingham formula adds rpaths to
  `bin/mrgingham` and the extension with `MachO::Tools.add_rpath`, then
  re-signs them, and likewise mrcal's extensions. `brew linkage` passes on
  macOS in CI.
  - mrbuild keeps rpaths that don't start with `@loader_path`, so passing
    `-Wl,-rpath,#{lib}` in `LDFLAGS` might replace the `MachO` code
    (untested). mrcal links its extensions with `$(LDFLAGS)`, but
    mrgingham's Makefile (v1.29, line 118) doesn't, so its extension would
    need an upstream one-liner.
- **OpenCV.** Homebrew's `opencv` is 5.0 (`opencv5.pc`, headers under
  `include/opencv5`). Upstream's `09b2055` supports it: it tries `opencv4`
  first, then `opencv5`, and includes `opencv2/features/features.hpp` on 5
  (in v1.29).
  In a formula build Homebrew's pkg-config can't see the host's OpenCV 4, so
  it finds 5.
  - opencv 5.1.0 (December 2026) renamed its libraries' sonames from `.500`
    to `.501`. mrgingham's first 1.29 bottles linked `.500`, and `brew test`
    failed with "libopencv_imgcodecs.so.500: cannot open shared object
    file". The `rebuild 1` bottles from tap PR #8 link `.501`. A bottle
    rebuild doesn't make `brew upgrade` reinstall (only a version or
    revision change does), so an older install needs `brew reinstall`.
    The next soname change needs a rebuild again.
  - `opencv5.pc` lists every module. Link with `-Wl,--as-needed` (Linux) or
    `-Wl,-dead_strip_dylibs` (macOS) to keep the five that mrgingham uses.
- **stb** isn't in Homebrew. It's header-only, so use a pinned `resource`.
  mrcal's `USE_LOCAL_STB_IMPLEMENTATION` defaults on for macOS; set it on Linux
  too. mrcal only needs `stb_image.h`, found as `<stb/stb_image.h>`.
- **Python packages** not in Homebrew are bundled as `resource`s, per
  Homebrew's Python rules.
  - Not in Homebrew: numpysane and gnuplotlib (mrgingham and mrcal), shapely
    (mrcal). mrgingham puts them in a `libexec` virtualenv with system site
    packages, which its Python script's shebang points at.
  - `pypi_packages package_name: "", extra_packages: ...` lets
    `brew update-python-resources` resolve them, as homebrew-core requires;
    neither project is on PyPI. mrgingham doesn't depend on `gnuplot` (it
    pulls in Qt, only for `--show`); a caveat says so.
  - In Homebrew: `numpy`, `scipy`, `gnuplot`, `python-packaging` (numpysane
    needs `packaging` on Python 3.12+, which lacks distutils) and `cv2` (from
    `opencv`). Building numpysane, gnuplotlib and pyyaml needs
    `python-setuptools`.
  - Always pass `build_isolation: false` to `pip_install`. With isolation, pip
    fetches build dependencies from PyPI and builds them from source; for
    shapely that means compiling numpy.
  - The formulae use python@3.15, the Python Homebrew's own Python formulae
    use. In October 2026 `opencv` moved to it (5.0.0_12 ships `cv2` for
    3.15 only), as did `cython`, `meson`, `python-packaging` and
    `python-setuptools`; `numpy` and `scipy` ship for both 3.14 and 3.15.
    Under 3.14, mrcal's build-time tests fail with "No module named 'cv2'".
    Python 3.15's argparse also rejects a help string with an unescaped `%`
    when the argument is added ("badly formed help string"); mrcal master
    fixed its one case in ce5d2517, and #67 brought that to 2.5.3.
    When Homebrew moves again, move vnlog, mrgingham and mrcal together.
  - shapely 2.2 builds with meson-python, which Homebrew lacks. meson-python
    and pyproject-metadata are pure Python, so mrcal stages their sources as
    build-only resources on the `PYTHONPATH`, alongside Homebrew's Cython
    (in `cython`'s libexec), and builds with Homebrew's `meson`. It also
    needs `ninja`, `pkgconf` and `geos`.
  - meson must run under the same Python as the build: on macOS, Cython's
    link test looks for the Python running meson, and fails ("Cython requires
    python3 dependency") otherwise. Homebrew's `meson` and the formulae are
    both on python@3.15, so that holds now.
  - mrcal's own package goes in python@3.15's site-packages, and its bundled
    packages in a `libexec` venv. A `.pth` file each way lets
    `python3.15 -c "import mrcal"` and the tools both work.
  - Python extension modules go into python@3.15's site-packages, so
    `python3.15 -c "import mrgingham"` works.
  - `mrcal-stereo --viz stereo` needs pyfltk and GL_image_display; they're
    left out for now (see the plan). The `mrcal-show-*` tools plot with
    Homebrew's `gnuplot` (qt, pngcairo, pdfcairo, svg): checked on Linux on
    2026-11-03, not yet on macOS.
- **vnlog** needs `mawk`, and `moreutils` for `vnl-ts`.
  - Its CPAN runtime modules become `resource`s in `libexec`, with `PERL5LIB`
    wrappers: Text::Table (which needs Text::Aligner). v1.45 takes `all`
    from List::Util, so List::MoreUtils is gone; v1.43 dropped
    String::ShellQuote. Its tests also need IPC::Run and Text::Diff (which
    needs Algorithm::Diff), installed in the build tree only.
  - The tools must stay together in `libexec/bin`: `vnl-join` runs
    `perl $RealBin/vnl-sort`, which fails on a shell wrapper.
  - `vnl-gen-header` emits `#include <vnlog/vnlog.h>`, so the headers go in
    `include/vnlog/`.
  - Its GNUmakefile uses `define VAR =`, which needs GNU make 3.82+. Build
    with `gmake` on macOS.
  - `vnl-sort`, `vnl-join` and `vnl-tail` wrap the system `sort`, `join` and
    `tail`, which are BSD versions on macOS. The test suite, which runs in the
    build, detects non-GNU `join` and `uniq` and then runs fewer tests.
- **mrgingham's zsh patch** (find `zsh` on the PATH) only matters for its test
  suite, and Linuxbrew hosts may lack `/bin/zsh`. The formula doesn't need it:
  the build runs only `test/test--mrgingham-find-board`, with the venv's
  Python.
- **livecheck.** With no `livecheck` block, livecheck matches every git tag.
  mrcal's `2023-07-26--triangulated-features-merged` tag then sorts as newer
  than 2.5.2, so autobump would open bogus PRs. mrbuild, libdogleg, mrgingham
  and mrcal restrict livecheck to `vX.Y[.Z]` tags. All five formulae use tag
  URLs, so autobump can bump them. Until 2026-12-07 it pushed its branch but
  couldn't open the PR: "GitHub Actions is not permitted to create or approve
  pull requests" (run 41356382715). The repository setting "Allow GitHub
  Actions to create and approve pull requests" is now on
  (`can_approve_pull_request_reviews`). GitHub starts no workflows for a PR
  opened with the built-in token, so test-bot won't run on an autobump PR:
  close and reopen it, or give the bump workflow a personal access token.
  The "credentials do not have sufficient scope" warning printed before that
  error is a red herring: Homebrew prints it after any failed API call when
  the token lacks the `repo` scope (`utils/github/api.rb:269-290`), and the
  built-in token has no OAuth scopes. Read the error after it.
- **Python.** Use Homebrew's built-in `Formula#python3` (`formula.rb:977`),
  not a formula's own `def python3`. It's a `Pathname` to the one
  `python@3.x` dependency, so the extensions' version comes from
  `Language::Python.major_minor_version(python3)`. `dep("python")`
  (`formula.rb:964`) finds that dependency without naming its version.
- **Formula names.** Dependencies within the tap are qualified
  (`harryweppner/calibration/vnlog`), so they can't resolve to a formula of
  the same name in another tap.
- **mrcal's tests.** `make test-nosampling` takes about a minute, so the
  build runs it. It needs zsh (a build dependency on Linux).
  `test-optimizer-callback.py` fails on master, after its regularization
  rework (Dima closed mrcal#63, which regenerated its reference data). 2.5.x
  doesn't have the rework, and the test passes there (24 of 24).
- **mrcal's near-singularity test** fails 6 of 1350 checks on Apple Silicon.
  mrcal's results match Linux's; at a rotation of exactly pi, r and -r are the
  same rotation, and the test's numpy reference takes the sign from roundoff.
  It's platform-dependent: skipping just the flipped cases dropped 1 case on
  Linux (1347 checks) and 2 on macOS (1344). mrcal#68 compared against the
  closer form instead; Dima committed his own version (49539dd0, in 2.5.3),
  and every check passes on all four platforms.
- **mrcal's upstream fixes**, both in 2.5.3:
  - Install `_attribute.h`: `mrcal.h` and `basic-geometry.h` include it, and
    `DIST_INCLUDE` missed it (#60 on master, #69 on `release-2.5`).
  - `minimath_generate.pl` used List::MoreUtils only for `pairwise`; it now
    uses `map`, so the build needs no CPAN module (#61). The generated
    header is byte-identical.
- **mrcal runs `mrgingham` and `vnl-filter`** as commands (corner finding in
  `calibration.py`, `mrcal-is-within-valid-intrinsics-region`), so it depends
  on both formulae.
- **pip:** mrcal's wheels (Linux x86_64, macOS 14+ arm64) cover Apple Silicon
  Macs, with vnlog and gnuplot, but have no mrgingham. The tap is what gives
  Mac users mrgingham.

## Local development

Linuxbrew is installed at `/home/linuxbrew/.linuxbrew`; `~/.bashrc.d/linuxbrew.sh`
puts it on the PATH. This host has `dpkg-dev` and `chrpath` (but no
`x86_64-linux-gnu-objdump`), which is what made mrbuild's Debian guesses and
rpath stripping show up here and not in CI.

`brew tap NAME PATH` clones the checkout, so uncommitted edits are invisible
to `brew`. The tap directory here is instead a symlink to this checkout:
`$(brew --repository)/Library/Taps/harryweppner/homebrew-calibration`.

`brew update` updates this checkout like any tap: it stashes uncommitted
changes and switches to `main`. Commit first, or afterwards run
`git checkout <branch> && git stash pop`. `HOMEBREW_NO_AUTO_UPDATE=1` stops
`brew install` from triggering it.

Homebrew 7 refuses to load formulae from untrusted taps. Naming a formula on
the command line trusts it, but its dependencies from this tap stay untrusted,
so run `brew trust harryweppner/calibration` (it's recorded in
`~/.homebrew/trust.json`). Trust is keyed by the tap's git remote, or by the
tap name when the tap is a symlink with no remote, so swapping between a clone
and the symlink needs trusting again. The symlink is trusted on this host.

```sh
brew tap harryweppner/calibration ~/Code/homebrew-calibration   # once
brew install --build-from-source harryweppner/calibration/NAME
brew test harryweppner/calibration/NAME
brew audit --strict --new harryweppner/calibration/NAME
brew linkage harryweppner/calibration/NAME
```

- Don't run `brew tap-new` or other developer commands casually: they switch
  on the global developer mode (`brew developer off` reverts it). `brew audit`,
  `brew style` and `brew livecheck` count, so turn it off after a session of
  formula work.
- The first `brew style` or `brew audit` installs Homebrew's style gems into
  its vendor bundle. Don't run one while a `brew install` is running: on
  2026-10-28 that crashed an install in its "fix install linkage" step.
- To work on another branch while the tap checkout stays on `main` (for
  installs), use a `git worktree`; `brew style` takes file paths.
- To build a branch: Homebrew 7 won't install from a file path, and a second
  tap symlinked to the worktree fails on duplicate formula names, so detach
  this checkout at the branch (`git switch --detach BRANCH`), build, and
  switch back. Use `brew reinstall --build-from-source`: on an installed
  formula, `brew install` says "already installed and up-to-date" and exits
  0 without building. Set `HOMEBREW_NO_AUTOREMOVE=1` when uninstalling, or
  autoremove takes the dependencies with it.
- homebrew/core is tapped here in full (for #330006), with Harry's fork as
  the remote `fork` and the branch `vnlog`. Keep its checkout on `main`.
- macOS can't be tested locally. Open a PR: `.github/workflows/tests.yml`
  runs `brew test-bot` on GitHub's macOS and Linux runners (about 25
  minutes for vnlog, mrgingham and mrcal, on 2026-12-05). test-bot only builds
  formulae that a PR changes. On a platform where a formula has no bottle
  yet, test-bot ignores its failed build and the job still shows green ("1
  failed step ignored!"), so check the job's annotations, not just the check
  mark.
- Publishing a green PR's bottles. The `mainline` ruleset (since 2026-11-03)
  requires a PR for `main` and lets only the admin role bypass it; the
  built-in GitHub Actions app can't be added to the bypass list on a
  personal-account repository (422, "must be part of the ruleset source or
  owner organization"). So `publish.yml` uploads the bottles to the
  releases, then fails at its push. Finish locally, as on 2026-12-05 for
  #8:
  1. `gh workflow run publish.yml -f pull_request=N` (uploads the bottles).
     If it fails at "Pull bottles" with `ReleaseAsset already_exists`, a
     release already has a file of the same name. test-bot numbers the
     bottles of a formula the PR adds `rebuild 0`, ignoring its bottle
     block, so re-adding a removed formula (#10: mrbuild 1.22 and
     libdogleg 0.18) collides with its old bottles. Check that they're
     superseded, delete those assets with `gh release delete-asset`, and
     rerun.
  2. `HOMEBREW_GITHUB_API_TOKEN=$(gh auth token) brew pr-pull --no-upload
     --tap=harryweppner/calibration N` applies the PR's commits on `main`.
     For #8, #9 and #10 (2026-12-05 and 12-06) it stopped there, without
     an error and without the bottle commits.
  3. If so: `gh run download <tests.yml run id>` and, per formula, `brew
     bottle --merge --write <its four .bottle.json>`, which commits "NAME:
     update VERSION bottle.".
  4. `brew fetch --force-bottle` checks the new bottle blocks against the
     uploaded files.
  5. `git push origin main` from Harry's account (admin bypass). The PR's
     commits say "Closes #N", so the push closes it. Then `brew developer
     off`.

## Conventions

- Commit messages carry no attribution lines.
- Upstream fixes go on a branch named `brew` in the checkouts under `~/Code`:
  `mrbuild`, `libdogleg`, `vnlog`, `mrgingham` and `mrcal`. The formula
  carries them as patches until upstream merges them.
- The GitHub remote is `HarryWeppner/homebrew-calibration`, public. It's a
  stopgap until upstream hosts the tap (the plan's next step); then leave a
  `tap_migrations.json` pointing at the new tap before archiving or deleting.

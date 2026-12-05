# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

A Homebrew tap (`harryweppner/calibration`) for Dima Kogan's camera-calibration
tools. Targets: macOS on Apple Silicon and Homebrew on Linux (x86_64, arm64).
Homebrew has no Intel-macOS OpenCV bottles, so Intel Macs are out of scope.
README.md is the user-facing doc.

## Plan

The goal (agreed with Dima, October 2026) is homebrew-core, with each project
as its own formula, in dependency order:

1. **mrbuild**: the build system, needed at build time by all the others.
2. **libdogleg**: needs `suite-sparse`.
3. **vnlog**: Perl tools, the C library `libvnlog`, and Perl and Python modules.
4. **mrgingham**: needs OpenCV.
5. **mrcal**: the C library, the Python package and the `mrcal-*` tools.

mrbuild and libdogleg fall short of homebrew-core's notability bar, so since
2026-12-05 the tap has three formulae: vnlog, mrgingham and mrcal. mrbuild is
a build-only resource in all three, and libdogleg is vendored in mrcal (phase
3). They come back as formulae only if homebrew-core grants an exception.

This tap is the proving ground until then. A formula is done when:

- `brew install --build-from-source` succeeds;
- `brew test` and `brew audit --strict --new` pass;
- `brew linkage` is clean;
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
   - Follow-up, not in the first homebrew-core PR: `mrcal-stereo --viz
     stereo` (pyfltk and GL_image_display). It works on Linux in a
     prototype; pyfltk 1.4.5.0 doesn't build with SWIG 4.5, and
     GL_image_display needs `-lstb` and `-lX11` fixes and probably an
     OpenGL 3.3 core context on macOS. Reported to Dima on 2026-11-03.
2. **The tap.** Three formulae on release tarballs since 2026-12-05 (five
   until then), CI on the full matrix. `brew audit --strict --new --online`
   passes, and `brew update-python-resources` runs on mrgingham and mrcal.
   Before tap PR #8 it had only ever run with `--print-only`, which returns
   before the check that refuses non-PyPI resources without a `livecheck`
   (mrcal's stb). The tap's audit doesn't check notability.
3. **homebrew-core.** Submitted by Harry (not Dima: the notability bar
   triples for the repo owner). Disclose the AI use in the PR, and answer
   reviewers personally, per Homebrew's AI policy: don't draft replies to
   maintainers. Non-maintainers may have one AI-assisted PR open at a time,
   so the formulae go one PR after another. Status on 2026-11-29:
   - #323321 (all five in one PR, 2026-11-04) is closed. SMillerDev asked
     for separate PRs, and said that being packaged by several Linux
     distributions waives notability.
   - #323674 (mrbuild 1.22, 2026-11-05) is open, blocked only by the
     notability audit (its single CI failure). SMillerDev answered the
     distribution list with "That's Debian, Debian, Debian and 'not
     actually part of the distro'" and suggested a personal tap. Harry
     proposed (11-06) bundling mrbuild as a build-only resource in vnlog,
     mrgingham and mrcal, and libdogleg in mrcal, and asked again (11-14)
     for an exception or that. On 11-29 he posted the dependency graph
     and argued for the standalone mrbuild formula after all (three
     bundled copies could drift apart), as a dependency of the vnlog,
     mrgingham and mrcal PRs, which all meet notability. No maintainer
     reply since 11-05, though SMillerDev is active daily elsewhere; no
     reviews, and CI still fails only the audit (Linux arm64).
   - homebrew-core's stale workflow labels a PR after 21 days without
     activity and closes it 7 days later; any comment or push resets it.
     From 11-29 that's about 12-20 and 12-27. Don't rebase just to reset
     it: there's no conflict, and it reruns CI that fails the same audit.
   - Most new formulae are approved by others: of 83 merged in the 30 days
     to 11-28, botantony approved 41, chenrui333 13, daeho-ro 12,
     SMillerDev 4. chenrui333 waived notability for xwpe (#288898) because
     other distributions ship it.
   - Precedent: SMillerDev authored tinyframe (#318714) and dnswire
     (#318715) on 2026-10-15 and skipped notability because Debian packages
     them ("should be fine for us"). Their canonical Codeberg repos have 0
     stars (the GitHub ones are archived), and Repology lists only Debian,
     its derivatives and yacp: weaker than mrbuild. They were added because
     the 1.8.0 autobump of `packetq` (#318473) failed on a missing
     `libdnswire`; all three merged within two days. packetq itself came in
     2017 (#14801, by a first-time contributor) as an 18-line formula with
     no dependencies, and needed nothing from Homebrew until 1.8.0. So
     the order was: notable tool first, self-contained; its new libraries
     years later, waived as dependencies of a core formula. The same order
     here: vnlog, mrgingham and mrcal first with mrbuild (and libdogleg)
     bundled, then optionally mrbuild and libdogleg as formulae, in
     tinyframe's position. 2017's review standard isn't today's, though.
   - Stalled reviews are common. Of 184 new-formula PRs since 2026-05-01
     that SMillerDev commented on, 12 were stale-closed after the
     contributor answered and no maintainer came back (about 9 with the
     ball clearly on Homebrew's side). The closest to ours: cozyvalues-gen
     (#284648) asked chenrui333 for a notability waiver, got code review
     from daeho-ro but no answer on the waiver, and was stale-closed; and
     mathjax (#299582), where SMillerDev said "a resource might work just
     as well… only a formula if users want it, or if multiple formulae
     need it", which supports bundling until the dependents are in core.
     workerd (#318062) asked "anything actionable?" on 11-12 and is still
     unanswered. A reply alone doesn't bring a maintainer back; other
     maintainers (botantony, daeho-ro, MikeMcQuaid) do join threads
     SMillerDev started, so asking another maintainer is normal.
   - Whom to ask (2026-11-28), one at a time, not several at once:
     - For a notability exception: chenrui333, the only maintainer seen
       waiving on distribution packaging (xwpe, #288898). Otherwise "feel
       free to raise again once notability is met" (#312357), and
       cozyvalues-gen's direct waiver request to them went unanswered.
     - For the bundling route (no exception): botantony, the most frequent
       new-formula approver, who approved dnswire. Strict on notability
       (#287788, #288047, #296765), which bundling avoids.
     - Not daeho-ro for an exception: they post a standard notability
       rejection on many PRs (10+ since July), though they approved
       tinyframe and dnswire and are fine for code review.
     - For a policy question (bundling or an mrbuild formula?): p-linnane
       wrote the shared package acceptance policy (July 2026; later edits
       by bevanjkay). A bigger ask; only if the first answer is unsure.
   - Bundling trade-offs: no exception needed, since vnlog, mrgingham and
     mrcal each meet 75 stars, and `./mrbuild` is how the formulae already
     build. But a new mrbuild release means bumping three formulae.
   - Bundling works (2026-12-05): tap PR #8, merged and published that day,
     made the tap three formulae, vnlog, mrgingham and mrcal, and deleted
     the mrbuild and libdogleg formulae. test-bot run
     47558980765 is green on all four platforms with no ignored steps:
     each formula built from source, passed `brew linkage --test
     --strict` from its bottle, and passed `brew test`. So vnlog can go to
     homebrew-core self-contained. What it takes:
     - mrbuild 1.22 is a `resource` staged as `./mrbuild`. vnlog never runs
       `make-pod-from-help`; mrgingham and mrcal `inreplace` its shebang to
       `#!/usr/bin/env perl`. `rewrite_shebang detected_perl_shebang`
       fails ("formula does not depend on Perl"): it needs Perl as a
       runtime dependency, not `uses_from_macos "perl" => :build`. The
       root fix is upstream, in mrbuild.
     - mrcal builds libdogleg 0.18 from its resource with its own
       Makefile, runs `./sample --check` in all four modes, and installs
       it into a scratch `DESTDIR` in the build tree: mrbuild's install
       rewrites rpaths and renames `__colon__` under all of `DESTDIR`
       (libexec would include the venv), and refuses an empty one. Pass
       `DIST_MAN= BIN_SOURCES=sample.c` to skip the man page and
       `test-misc`. Then `cp_r` the library into `libexec/lib` with
       `dereference_root: false`, and build with `-I` on the scratch
       include and `-L`/`-Wl,-rpath` on `libexec/lib`. mrbuild keeps the
       absolute rpath, and macOS linkage passes in CI.
     - `Resource#stage` ignores its target when given a block
       (`resource.rb:191-196`), so a staged tree is gone after the block.
     - `Pathname#install` moves symlinks with the system `mv`, which on
       this Fedora host fails across filesystems (`/var/tmp` to the
       Cellar) on the SELinux context, as an empty `RuntimeError`.
     - Every non-PyPI resource needs a `livecheck` (stb: `skip`), or
       `brew update-python-resources` refuses the formula; and the
       resources without one must be contiguous, with no comment between
       them, or it can't rewrite them. It then puts them in alphabetical
       order, and proposes pyyaml 6.0.4 for mrcal (not taken in #8).
     - No `revision`: existing tap installs keep working. autoremove skips
       formulae it can't load (`utils/autoremove.rb`), so the orphaned
       libdogleg keg stays; `brew uninstall libdogleg mrbuild` removes
       them. A revision would also fail `brew audit --new`.
     - To test locally: Homebrew 7 won't install from a file path, and a
       second tap symlinked to the worktree fails on duplicate formula
       names, so detach this checkout at the branch, build, and switch
       back. Uninstall the old libdogleg and mrbuild first: the old
       keg's `dogleg.h` in the prefix hid a missing `-I`. Set
       `HOMEBREW_NO_AUTOREMOVE=1` when uninstalling, or autoremove takes
       the dependencies with it.

Notability (30 forks, 30 watchers or 75 stars; 90/90/225 for self-submission;
the audit fails only if all three are short, and "watchers" is GitHub's
`subscribers_count`), 2026-11-28: mrcal 343 stars and 36 forks, vnlog 179
stars, mrgingham 78 stars (over the line since November), libdogleg 28 stars,
15 forks and 3 watchers, mrbuild 15 stars, 4 forks and 2 watchers. Repology
lists libdogleg and mrbuild only in Debian, Debian derivatives and the AUR;
vnlog is also in GNU Guix. So libdogleg and mrbuild need an exception or
bundling. GL_image_display (for `--viz stereo`) has 2 stars, 0 forks and 1
watcher (2026-11-03), so it waits for a follow-up PR.

## Versions, patches and sources

Track the pins and patches in `~/Code/calibration-containers`, which builds the
same tools as Podman images:

- `sources.lock` holds the upstream URL and ref.
- `patches/NAME/*.patch` holds the fixes.
- `.cache/src/NAME/` holds exported, patched sources, handy for grepping.

The tap's versions in December 2026, all release tags:

| Source | Version | In the tap |
|---|---|---|
| mrbuild | v1.22 | resource in vnlog, mrgingham and mrcal |
| libdogleg | v0.18 | resource in mrcal |
| vnlog | v1.45 | formula |
| mrgingham | v1.29 | formula |
| mrcal | v2.5.3 | formula |

A new mrbuild release means bumping its resource in all three formulae.

calibration-containers' pins date from October 2026 and are older.
Upstream's macOS wheel build is a working recipe for the macOS dependencies:
`mrcal/packaging/build-deps-{common,macos}.sh`.

## Findings that shape the formulae

- **mrbuild** is build-only Makefile fragments plus `make-pod-from-help`. Each
  formula stages its release tarball as a `resource` in `./mrbuild`, which
  every project's `choose_mrbuild.mk` checks first (newer ones also look in
  `$(HOMEBREW_PREFIX)/include/mrbuild`). Until 2026-12-05 it was a formula
  that installed them as Debian does, in `include/mrbuild` and `bin`.
- **Install paths.** Pass mrbuild's `INSTALL_ROOT_*` and `DESTDIR` explicitly.
  The Linux defaults guess Debian or Fedora layouts (`USRLIB`).
  - Set `INSTALL_ROOT_PY3_MODULES`. mrbuild up to v1.21 took
    `PY3_MODULE_PATH` from `distutils`, which Python 3.12+ lacks; v1.22
    falls back to `sysconfig` (eeba340).
  - mrcal does `#include <dogleg.h>`, so its build gets `-I` on the include
    directory of libdogleg's scratch install root (`INSTALL_ROOT_INCLUDE`);
    only the library is installed (phase 3).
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
  than 2.5.2, so autobump would open bogus PRs. mrgingham and mrcal restrict
  livecheck to `vX.Y[.Z]` tags, as do the bundled mrbuild and libdogleg
  resources. All three formulae use tag URLs now, so autobump can bump them. Its PRs fail with "HOMEBREW_GITHUB_API_TOKEN
  credentials do not have sufficient scope" (cause unconfirmed).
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
- **Alternative:** mrcal's pip wheels already cover Apple Silicon Macs (with
  vnlog and gnuplot), but have no mrgingham. A tap with just mrgingham and
  vnlog, used alongside `pip install mrcal`, is a cheaper fallback.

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
- macOS can't be tested locally. Open a PR: `.github/workflows/tests.yml`
  runs `brew test-bot` on GitHub's macOS and Linux runners (about 25
  minutes for all three formulae, on 2026-12-05). test-bot only builds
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
  2. `HOMEBREW_GITHUB_API_TOKEN=$(gh auth token) brew pr-pull --no-upload
     --tap=harryweppner/calibration N` applies the PR's commits on `main`.
     On 2026-12-05 it stopped there, without an error and without the
     bottle commits.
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
  temporary demonstration until upstream hosts the tap; then leave a
  `tap_migrations.json` pointing at the new tap before archiving or deleting.

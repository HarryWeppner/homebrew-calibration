require "language/perl"

class Mrbuild < Formula
  include Language::Perl::Shebang

  desc "Make-based build system for C/C++ libraries, tools and Python extensions"
  homepage "https://github.com/dkogan/mrbuild"
  url "https://github.com/dkogan/mrbuild/archive/refs/tags/v1.22.tar.gz"
  sha256 "a622adac0a4184dbf7374c114337f6699e1ec4691fb35ec3105f66f6aeb18fd2"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://github.com/HarryWeppner/homebrew-calibration/releases/download/mrbuild-1.22"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "ce0c3a22dc894f895f4b34c944057bb667581520364e423a2c4bd04c2ed528e1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "0b01d1610f121c4bcecc998d8f363cdb135f335d104b6d01c6edde8e37cb65bb"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "b101df50fc75efe057ed3b3230f2ce534d4c24c790b4489ed363a0cf4a2f9ef4"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "9c63a8fb57b4715cb283ef5c2ad8e6f2cd2ee1bd8eaa9b933690d87e2535fec6"
  end

  uses_from_macos "perl"

  def install
    # Where Debian's package puts them, and where projects' choose_mrbuild.mk
    # looks: include/mrbuild and bin
    (include/"mrbuild").install "Makefile.common.header", "Makefile.common.footer"
    bin.install "bin/make-pod-from-help"
    rewrite_shebang detected_perl_shebang, bin/"make-pod-from-help"
  end

  test do
    (testpath/"hello.c").write <<~C
      #include "hello.h"
      int hello_answer(void) { return 42; }
    C
    (testpath/"hello.h").write "int hello_answer(void);\n"
    (testpath/"hello-tool.c").write <<~C
      #include <stdio.h>
      #include "hello.h"
      int main(void) { printf("%d\\n", hello_answer()); return 0; }
    C
    (testpath/"Makefile").write <<~MAKE
      include #{include}/mrbuild/Makefile.common.header
      PROJECT_NAME := hello
      ABI_VERSION  := 1
      TAIL_VERSION := 2
      LIB_SOURCES  := hello.c
      BIN_SOURCES  := hello-tool.c
      DIST_INCLUDE := hello.h
      include #{include}/mrbuild/Makefile.common.footer
    MAKE

    system "make"
    assert_equal "42", shell_output("./hello-tool").strip

    system "make", "install", "DESTDIR=#{testpath}/inst", "USE_DEBIAN_PATHS=",
           "INSTALL_ROOT_LIB=/lib", "INSTALL_ROOT_BIN=/bin", "INSTALL_ROOT_INCLUDE=/include"
    libs = (testpath/"inst/lib").children.map { |f| f.basename.to_s }.sort
    expected = if OS.mac?
      %w[libhello.1.2.dylib libhello.1.dylib libhello.dylib]
    else
      %w[libhello.so libhello.so.1 libhello.so.1.2]
    end
    assert_equal expected, libs
    assert_path_exists testpath/"inst/include/hello.h"

    # make-pod-from-help turns argparse-style --help output into POD
    (testpath/"tool").write <<~EOS
      #!/bin/sh
      cat <<'HELP'
      usage: tool [-h]

      Says hello

      Synopsis:

        $ tool
        hello

      optional arguments:
        -h, --help  show this help message and exit
      HELP
    EOS
    chmod "+x", testpath/"tool"
    pod = shell_output("#{bin}/make-pod-from-help ./tool")
    assert_match "Says hello", pod
    assert_match "=head1 SYNOPSIS", pod
  end
end

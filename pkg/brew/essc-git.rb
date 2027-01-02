class EsscGit < Formula
  desc "Universal, ultra-lightweight hybrid systems programming language (E// compiler and bytecode VM)"
  homepage "https://github.com/AndresDev859674/ess-lang"
  url "https://github.com/AndresDev859674/ess-lang.git", branch: "master"
  license "BSD-2-Clause"
  head "https://github.com/AndresDev859674/ess-lang.git", branch: "master"

  depends_on "nasm" => :build
  depends_on "binutils" => :recommended

  def install
    system "make", "CC=#{ENV.cc}"
    bin.install "essc"
    bin.install "essvm"
    (share/"e-lang/lib").install Dir["lib/*"]
    doc.install "README.md", "LICENSE", Dir["docs/*"], Dir["releases/*"], Dir["tools/*"]
  end

  def caveats
    <<~EOS
      essc emits native ELF/PE/flat-binary targets (x86/x86_16, ARM32, RISC-V64,
      MIPS, PowerPC, Windows PE). It does not currently generate Mach-O binaries.
      The compiler itself runs on macOS; use a supported target/toolchain when
      cross-compiling.
    EOS
  end

  test do
    (testpath/"hello.ess").write <<~EOS
      fn main() -> u64 {
          sys_write(1, "hello\\n", 6);
          ret 0;
      }
    EOS
    assert_match "usage:", shell_output("#{bin}/essc --help")
    system "#{bin}/essc", "--emit-asm", testpath/"hello.ess", "-o", testpath/"hello"
    assert_predicate testpath/"hello.asm", :exist?
    assert_predicate bin/"essvm", :exist?
  end
end

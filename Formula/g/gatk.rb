class Gatk < Formula
  include Language::Python::Shebang

  desc "Genome Analysis Toolkit for variant discovery in sequencing data"
  homepage "https://gatk.broadinstitute.org/"
  url "https://github.com/broadinstitute/gatk/releases/download/4.7.0.0/gatk-4.7.0.0.zip"
  sha256 "d093d2693b1626361a413ca59d6d4a0bf968717f280a8fd9ce060b25eb2ed1db"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on "openjdk@17"
  depends_on "python@3.14"

  def install
    jar = "gatk-package-#{version}-local.jar"
    libexec.install "gatk", jar
    rewrite_shebang detected_python_shebang, libexec/"gatk"
    (bin/"gatk").write_env_script libexec/"gatk", GATK_LOCAL_JAR: libexec/jar,
                                                  PATH:           "#{formula_opt_bin("openjdk@17")}:$PATH"
    bash_completion.install "gatk-completion.sh"
  end

  test do
    (testpath/"ref.fasta").write <<~EOS
      >chr1
      GCTAGCTAGCTAGCTAGCTAGCTAGCTAGCTAGCTAGCTAGCTAGCTAGC
      TTTTGGGGCCCCAAAATTTTGGGGCCCCAAAATTTTGGGGCCCCAAAATT
    EOS
    system bin/"gatk", "--java-options", "-Xmx1g", "CreateSequenceDictionary", "-R", "ref.fasta"
    assert_match "SN:chr1\tLN:100", (testpath/"ref.dict").binread

    (testpath/"in.vcf").write <<~EOS
      ##fileformat=VCFv4.2
      ##contig=<ID=chr1,length=100>
      #CHROM\tPOS\tID\tREF\tALT\tQUAL\tFILTER\tINFO
      chr1\t10\t.\tA\tG\t50\t.\t.
      chr1\t20\t.\tC\tT\t20\t.\t.
    EOS
    system bin/"gatk", "VariantFiltration", "-V", "in.vcf", "-O", "out.vcf",
           "--filter-name", "LowQual", "--filter-expression", "QUAL < 30"
    assert_match "LowQual", (testpath/"out.vcf").binread
  end
end

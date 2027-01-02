{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  gmp,
  gnat,
  ...
}:
# Upstream's prebuilt binary. Building from source needs libadalang, langkit, gnatformat and a dozen
# other AdaCore libraries that nixpkgs doesn't package.
stdenv.mkDerivation (finalAttrs: {
  pname = "ada-language-server";
  version = "2027.0.202610121";

  src =
    let
      sources = {
        x86_64-linux = {
          arch = "x64";
          hash = "sha256-lxXwGbGTnBcYKTWTZzWc0pXwpOlhXW/qCAcFly4iCnA=";
        };
        aarch64-linux = {
          arch = "arm64";
          hash = "sha256-APGIK9p7s8Sx1ZRkP1l9UIzXiDN6AxQGXQCgq+Xqy6Y=";
        };
      };
      source =
        sources.${stdenv.hostPlatform.system}
          or (throw "ada-language-server: unsupported system ${stdenv.hostPlatform.system}");
    in
    fetchurl {
      url = "https://github.com/AdaCore/ada_language_server/releases/download/${finalAttrs.version}/als-${finalAttrs.version}-linux-${source.arch}.tar.gz";
      inherit (source) hash;
    };

  sourceRoot = "integration/vscode/ada";

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];
  buildInputs = [
    gmp
    (lib.getLib stdenv.cc.cc) # libgcc_s
  ];

  # The tarball also holds a 350MB .debug file, which is left out.
  # The server finds the standard library relative to the compiler on PATH, which fails for nixpkgs'
  # wrapped gnat (even one from a dev shell), so fall back to the unwrapped one.
  # Not wrapProgram: it passes the wrapper script as argv[0], which the server opens as its own executable
  # when it logs an exception. That fails on a script and kills the server.
  installPhase = ''
    runHook preInstall
    install -Dm755 */linux/ada_language_server -t $out/libexec
    makeWrapper $out/libexec/ada_language_server $out/bin/ada_language_server \
      --suffix PATH : ${lib.makeBinPath [ gnat.cc ]}
    runHook postInstall
  '';

  meta = {
    description = "Language server for Ada and SPARK";
    homepage = "https://github.com/AdaCore/ada_language_server";
    mainProgram = "ada_language_server";
    license = lib.licenses.gpl3Only;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})

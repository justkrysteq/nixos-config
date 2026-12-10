{
  lib,
  buildDotnetModule,
  dotnetCorePackages,
  fetchFromGitHub,
  fontconfig,
  stdenv,
  runCommand,
}:
let
  avaloniaVS = fetchFromGitHub {
    owner = "SuessLabs";
    repo = "AvaloniaVS-Legacy";
    rev = "66818dc6eb5100a82d4a1c4000b1db367862efe5";
    hash = "sha256-kHZyrXC75rhT8u0goa5/vxnhFDRXnCi0uhzH8wInmgQ=";
  };

  xamlStyler = fetchFromGitHub {
    owner = "SaverinOnRails";
    repo = "XamlStyler";
    rev = "b9435a072bb779db7b3561e015788733c82a55c5";
    hash = "sha256-Vq5zp09Cto07jiJA8o7wqv19JWrV5TzWgTP+uG/kOz0=";
  };

  solutionParser = fetchFromGitHub {
    owner = "AvaloniaUI";
    repo = "SolutionParser";
    rev = "f5b432be1e9587c4343a5784ac8ad6693614f9e7";
    hash = "sha256-0Xda5fyeyqBSKjVg9R0gu8UorP3Piw96XU8dJVCyx4Q=";
  };
in
buildDotnetModule {
  pname = "avalonia-ls";
  version = "0-unstable-2025-02-14";

  src = fetchFromGitHub {
    owner = "SaverinOnRails";
    repo = "ls-for-avalonia";
    rev = "cc8aed50c84b0711472a51af906f63e5c037a529";
    hash = "sha256-rp/RUw593d1zOoSZ2yGe6iKL8CUbX2BfhMhciJ1HEAs=";
    # fetchSubmodules = true;
  };

  projectFile = [
    "src/AvaloniaLSP/AvaloniaLanguageServer/AvaloniaLanguageServer.csproj"
    "src/SolutionParser/SolutionParser.csproj"
    "src/XamlStyler/src/XamlStyler.Console/XamlStyler.Console.csproj"
    "src/AvaloniaPreview/AvaloniaPreview.csproj"
  ];

  nugetDeps = ./deps.json;

  dotnet-sdk = with dotnetCorePackages; combinePackages [
    sdk_8_0
    sdk_9_0
    sdk_10_0
  ];
dotnet-runtime =
    let
      combined = with dotnetCorePackages; combinePackages [
        sdk_8_0
        sdk_9_0
        sdk_10_0
      ];
    in
    (runCommand "dotnet-combined-unwrapped" { } ''
      mkdir -p "$out/share/dotnet" "$out/bin"
      cp -aL "${combined}/share/dotnet/." "$out/share/dotnet/"
      cp -aL "${combined}/nix-support" "$out/nix-support"
      ln -s "$out/share/dotnet/dotnet" "$out/bin/dotnet"
    '') // { inherit (combined) passthru; };
  # Needed if AvaloniaPreview/SkiaSharp loads native font/C++ libraries
  runtimeDeps = [
    fontconfig
    stdenv.cc.cc.lib
  ];

  executables = [
    "AvaloniaLanguageServer"
    "SolutionParser"
    "xstyler"
    "AvaloniaPreview"
  ];

  postPatch = ''
    rm -rf src/AvaloniaVS
    mkdir -p src/AvaloniaVS
    cp -a ${avaloniaVS}/. src/AvaloniaVS/

    rm -rf src/XamlStyler
    mkdir -p src/XamlStyler
    cp -a ${xamlStyler}/. src/XamlStyler/

    rm -rf src/SolutionParser
    mkdir -p src/SolutionParser
    cp -a ${solutionParser}/. src/SolutionParser/

    substituteInPlace src/XamlStyler/src/XamlStyler.Console/XamlStyler.Console.csproj \
      --replace-fail '</Project>' '  <PropertyGroup><TargetFrameworks></TargetFrameworks><TargetFramework>net9.0</TargetFramework></PropertyGroup>
    </Project>'
  '';

  postFixup = ''
    mv "$out/bin/AvaloniaLanguageServer" "$out/bin/avalonia-ls"
    mv "$out/bin/SolutionParser" "$out/bin/avalonia-solution-parser"
    mv "$out/bin/xstyler" "$out/bin/xaml-styler"
    mv "$out/bin/AvaloniaPreview" "$out/bin/avalonia-preview"
  '';

  meta = {
    description = "Standalone Language Server for Avalonia XAML files";
    homepage = "https://github.com/SaverinOnRails/ls-for-avalonia";
    license = lib.licenses.mit;
    mainProgram = "avalonia-ls";
    platforms = dotnetCorePackages.sdk_9_0.meta.platforms;
  };
}

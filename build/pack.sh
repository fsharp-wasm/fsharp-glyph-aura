#!/usr/bin/env bash
# pack.sh — the NuGet package of GlyphAura: dist/nupkg/GlyphAura.<version>.nupkg
#
#   bash build/pack.sh [version]        # default: the version of the project
#
# Nothing is published; the release workflow uploads what this makes.  FSharp.Graphics.Host (fsharp-wasm-graphics) names this package by the version it was built with,
# so a release here carries the same version as the one there.
set -euo pipefail
# The libraries ask for the lowest FSharp.Core they work with (10.0.100), not the one of the SDK that packs them: the release of 0.2.0-preview was packed on a runner with SDK 11 and asked its
# consumers for FSharp.Core 11.0.102, which an application on SDK 10 does not have (a FileNotFoundException at run time, found 2026-12-25).  A property given on the command line reaches every
# project of the pack, the layers below included; it is not in Directory.Build.props because a build there would then mix projects of two FSharp.Core versions (the submodules' own).
FSCORE=(-p:FSharpCoreImplicitPackageVersion=10.0.100)
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/dist/nupkg"
VERSION_ARG=()
[[ $# -gt 0 ]] && VERSION_ARG=("-p:Version=$1")
rm -rf "$OUT"; mkdir -p "$OUT"
dotnet pack "$ROOT/src/GlyphAura/GlyphAura.fsproj" -c Release "${VERSION_ARG[@]}" "${FSCORE[@]}" -o "$OUT" --nologo -v q
ls -1 "$OUT"

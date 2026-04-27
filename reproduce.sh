#!/usr/bin/env bash
# Reproduces the issue discussed in https://github.com/bufbuild/buf/pull/4501.
#
# Workspace contains one local file at proto/google/protobuf/local.proto and
# depends on buf.build/protocolbuffers/wellknowntypes.
#
# Both buf.gen templates apply paths: [google/protobuf] — a filter that, in the
# directory case, the workspace already resolves to a single target file, but
# in the binary_image case is re-applied post-hoc and clobbers is_import on
# every wellknowntype that happens to live under google/protobuf/.
#
# This is a very silly example, but easily illustrates this edge-case that
# leads to behaviour that you can argue either way as being expected our
# surprising, depending on what you're trying to achieve!
set -euo pipefail
cd "$(dirname "$0")"

echo "==> buf version"
buf --version

rm -rf gen-from-directory gen-from-binary-image image.binpb

echo
echo "==> Building plugin"
( cd tools/list-files-plugin && go build -o ../../bin/list-files-plugin . )

echo
echo "==> Resolving deps (wellknowntypes)"
buf dep update

echo
echo "==> Building binary image of the workspace"
buf build . -o image.binpb

echo
echo "==> Variant A: directory input — buf generate --template buf.gen.directory.yaml"
buf generate --template buf.gen.directory.yaml

echo
echo "==> Variant B: binary_image input — buf generate --template buf.gen.binary_image.yaml"
buf generate --template buf.gen.binary_image.yaml

echo
echo "==> Files generated from directory input:"
( cd gen-from-directory && find . -type f | sort )

echo
echo "==> Files generated from binary_image input:"
( cd gen-from-binary-image && find . -type f | sort )

echo
dir_count=$(find gen-from-directory -type f | wc -l | tr -d ' ')
img_count=$(find gen-from-binary-image -type f | wc -l | tr -d ' ')
echo "==> Counts: directory=${dir_count} binary_image=${img_count}"

if [ "${img_count}" -gt "${dir_count}" ]; then
  echo "Reproduced: binary_image input generated ${img_count} files, directory input generated ${dir_count}."
  echo "The extra files are wellknowntypes whose is_import flag was clobbered by the path filter."
  exit 0
else
  echo "Didn't reproduce... that's weird."
  exit 0
fi

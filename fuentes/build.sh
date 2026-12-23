#!/bin/sh
# uso: DASM=/ruta/dasm ./build.sh     (sin DASM, busca ../ext/dasm: carpeta dentro del banco)
cd "$(dirname "$0")"
[ -z "$DASM" ] && [ -d ../ext/dasm ] && DASM=$(pwd)/../ext/dasm
D=${DASM:?indica la carpeta de dasm: DASM=/ruta/dasm}
python3 tools/gen_gfx.py && python3 tools/gen_text.py && \
$D/bin/dasm locura.asm -I. -I$D/machines/atari2600 -f3 -oLOCURA.bin -slocura.sym -llocura.lst

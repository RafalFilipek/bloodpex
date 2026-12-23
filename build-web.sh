#!/bin/sh
# Builds the engine to WebAssembly and packs it, with the sample data, into web/engine.js.
# Needs Clang 20+ with wasm-ld, for example from wasi-sdk: WASI=/path/to/wasi-sdk ./build-web.sh
set -eu
cd "$(dirname "$0")"
BLOOD_CC="$WASI/bin/clang" BLOOD_WASM_LD="$WASI/bin/wasm-ld" \
  blood build impex --target wasm32-unknown-unknown --emit cdylib -o web/impex.wasm
node -e '
const fs=require("fs"),t=f=>fs.readFileSync("data/"+f,"utf8");
fs.writeFileSync("web/engine.js","window.IMPEX="+JSON.stringify({wasm:fs.readFileSync("web/impex.wasm").toString("base64"),
  doc:t("oferty.json"),schema:t("oferta.schema.json"),dictionary:t("slownik.impex"),script:t("zmiany.impex"),
  tables:{sets:JSON.parse(t("tabela/zestawy.json")),schema:JSON.parse(t("tabela/oferta.schema.json")),model:JSON.parse(t("tabela/model.json")),dictionary:t("tabela/slownik.impex"),sample:t("tabela/zmiana.tsv")}})+"\n")'
rm web/impex.wasm

# bloodpex

Silnik masowych zmian zagnieżdżonych ofert JSON, następca pomysłu SAP Commerce ImpEx. Napisany w Blood (pre-alpha). Rozmawiaj z autorem po polsku. Składnię skryptu i tabel opisuje `README.md`.

## Narzędzia

- Wersja języka: Blood 0.0.19. Nie podnoś jej bez pytania, nowsze mogą nie skompilować kodu.
  `sh install.sh --version 0.0.19` (skrypt: https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh), potem `export PATH="$HOME/.blood/bin:$PATH"`. Potrzebny `clang`.
- Dokumentacja języka offline: `blood guide list`, `blood guide <temat>`. Skill: `skills/blood/SKILL.md` w repo języka.
- Po każdej zmianie: `blood check`, `blood test`, na koniec `blood lint`.
- Po zmianie silnika lub `data/`: `WASI=/ścieżka/wasi-sdk ./build-web.sh` (Node, Clang 20+ z `wasm-ld`). `web/engine.js` jest generowany.

## Decyzje

- Dwa wejścia, jeden silnik: tabele dla redaktorów, skrypt dla technicznych. Oba kompilują się do tych samych bloków i mają te same kontrole.
- Skrypt działa jak arkusz: kolejność linii nie zmienia wyniku. Pilnuje tego prawo w `law_tests.blood`.
- Numery, nazwy i `[?x]` dotyczą listy sprzed skryptu.
- Wynikiem jest JSON Patch (RFC 6902). Zapis jest wszystko albo nic.
- Kod oferty jest unikalny i nadaje go redaktor. Kluczem ceny w tabelach jest „Od miesiąca”.
- Poprawność sprawdza Blood (`pkg/verify`), nie skrypty w Pythonie.
- Komunikaty dla redaktora są po polsku, wskazują linię lub komórkę i podpowiadają poprawkę.

## Czego jeszcze nie ma

- kolejności wierszy w tabelach,
- karuzel z kodami produktów, kart, banerów i rzeczy współdzielonych,
- tabel w CLI oraz wczytywania własnego JSON-a na stronie,
- szablonów skryptów z parametrami.

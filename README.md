# bloodpex

Skrypt zmian dla zagnieżdżonych ofert: następca pomysłu ImpEx, napisany w [Blood](https://github.com/anomalyco/blood) 0.0.19. Prototyp.

```
$święta
  hasło: Hit na święta

love-24
  $święta
  cena: 99,99
  cena_2 = cena + 20

+love-36 like love-24
  umowa: 36
  cena = @love-24.cena - 10%

*
  dla_czytnika: {cena} złotych miesięcznie {dopisek}
```

## Język

| Zapis | Znaczenie |
|---|---|
| `love-24` | zmień tę ofertę; nieznane id to błąd |
| `+love-36 like love-24` | utwórz, jeśli jej nie ma (z kopii), a jeśli jest, zmień |
| `-love-0` | usuń ofertę |
| `love-24, love-12`, `* if umowa = 24 and cena > 100` | wiele ofert naraz (`=`, `!=`, `<`, `>`, `and`) |
| `pole: tekst` | tekst; `{pole}` wstawia wartość, `{{` to zwykły nawias |
| `pole = wyrażenie` | `+`, `-` i procenty, liczone od lewej, do grosza |
| `lista += $obiekt` | dopisz; element o tej samej nazwie zostanie zaktualizowany |
| `- pole` | usuń pole albo element listy |
| `$nazwa` | lokalna wartość, obiekt albo zestaw zmian |
| `@love-24.cena` | końcowa wartość z innej oferty, gdziekolwiek stoi w skrypcie |
| `lista[0]`, `[nazwa]`, `[pole=wartość]`, `[*]` | element listy: numer liczony od 0, nazwa, pole albo wszystkie; brak elementu to błąd |
| `lista[?1]`, `[?nazwa]` | zmień, jeśli jest; gdy nie ma go w żadnej ofercie, silnik ostrzega |
| `lista[+1]`, `[+nazwa]` | zmień albo utwórz; numer musi być następny w kolejności |
| `.pole` | pole obok zapisywanego |
| `id \| cena \| hasło` | tabela: pusta komórka nie zmienia, `-` usuwa, `=` liczy |

## Arkusz, nie lista kroków

Kolejność linii nie ma znaczenia (poza kolejnością dopisywania do list i nowych ofert). Silnik układa obliczenia według zależności.

- **Wygrywa zapis bardziej szczegółowy:** `love-24`, potem `* if ...`, potem `*`. Linia wpisana wprost wygrywa z linią z zestawu `$nazwa`.
- **Dwa równorzędne zapisy tego samego pola** to błąd z numerami obu linii. Kółko zależności też.
- **`cena = cena - 10%`** czyta wartość spod spodu: z ogólniejszej reguły albo sprzed skryptu. Tak samo warunek na polu, które jego blok zmienia.
- **Numery, nazwy i `?`** zawsze dotyczą listy sprzed skryptu, także gdy skrypt coś usuwa, dopisuje albo zmienia nazwę. Element dopisany po nazwie nie ma jeszcze numeru.
- **Usuwanie ofert** dzieje się na końcu, więc `+nowa like stara` i `-stara` razem zmieniają id.

Zwykły tekst wpisany w pole sformatowane zamienia się w dokument Lexical (`**pogrubienie**`, ` / ` rozdziela akapity).
`one default: attributes` w słowniku działa jak przełącznik: włączenie `default` w jednej ofercie wyłącza je w innych z tymi samymi `attributes`.
Krótkie nazwy (`cena`) i klucze list są w `data/slownik.impex`.

## Tabele

Drugie wejście do tego samego silnika, dla redaktorów. Zmiana to lista tabel: zestaw, lista, tryb i wiersze.

```
Internet domowy	Oferty › Ceny	zastąp
Kod oferty	Od miesiąca	Do miesiąca	Kwota
net-600-24m	1	6	30
net-600-24m	7	24	60
```

- Tryby: `zmień`, `dodaj lub zmień`, `zastąp`, `usuń` (w JSON-ie `update`, `upsert`, `replace`, `remove`).
- Pusta komórka nic nie zmienia, `(wyczyść)` usuwa wartość. W JSON-ie to `null` i `""`.
- Wiersz wskazuje klucz, nigdy pozycja. Kluczem ceny jest „Od miesiąca”; okresy jednej oferty nie mogą na siebie nachodzić.
- `data/tabela/model.json` mówi, które listy i kolumny wolno zmieniać i jak nazywają się w formularzu. Reszta jest nietykalna.
- `data/tabela/oferta.schema.json` to schemat oferty z propozycją zmian: wymagane `id`, pola `name`, `fromMonth`, `toMonth`.
- Strona: `web/tabela.html`.

## Uruchomienie

    blood test
    blood build impex.main -o impex
    ./impex plan data/oferty.json data/oferta.schema.json data/slownik.impex data/zmiany.impex

`plan` pokazuje zmiany, `patch` wypisuje JSON Patch (RFC 6902), `apply` wypisuje nowe oferty. Pliki wejściowe zostają bez zmian.

Strona: `web/index.html` przez dowolny serwer plików, np. `npx serve web`. Po zmianie silnika uruchom `WASI=/ścieżka/wasi-sdk ./build-web.sh`.

## Pliki

- `script.blood`: język
- `plan.blood`: arkusz, czyli zależności, pierwszeństwo i kolejność obliczeń
- `engine.blood`: odczyt i zapis pól, porównanie, JSON Patch
- `schema.blood`: typy i walidacja (podzbiór JSON Schema, bez `format`)
- `table.blood`: tabele, błędy w komórkach i plan
- `main.blood`: CLI i wejście dla przeglądarki
- `impex_tests.blood`: przykłady; `table_tests.blood`: tabele; `law_tests.blood`: prawa silnika na losowych ofertach i skryptach (`pkg/verify`)

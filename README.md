# Patrologia Latina (Corpus Corporum → Dapytains)

TEI of Migne's *Patrologia Latina* from the University of Zurich's Corpus Corporum (mlat.uzh.ch, corpus 38; plain, non-lemmatised
XML), restructured for [Dapytains](https://github.com/distributed-text-services/MyDapytains).

- `default` tree: nested `div[@type='textpart']`, `@n` numbered 1..N (Migne's `div1`, `div2`…).
- `physical` tree: `pb[@ed='PL']`, `@n` = Migne column + section (`897A`, `1345D`; zero padding removed). A column printed exactly twice gets `sq` on its second occurrence (`725Asq`), 3+ times `-2`, `-3`… (see `build.log`); in a
  source text. Texts without any page break have no physical tree.
- Author collection identifier = Biblissima item URI (matched on Wikidata/GND identifiers), else
  `urn:placeholder:biblissima:mlat-author-<id>`. Every other id (MLAT, VIAF, GND, Mirabile, Wikidata…) is a `dc:identifier`.
- Work identifier `https://mlat.uzh.ch/browser?path=38/<author>/<work>` (ad hoc URI, no CTS URN), resource `…/<work>/<text>`; authors: Biblissima URI, else `urn:placeholder:biblissima:mlat-author-<id>`.

```
scripts/fetch_mlat.py        download + cache (raw/), 1 request / 2 s      --authors 1700 … | --all
scripts/align_biblissima.py  raw/biblissima.json (+ candidates for review)
scripts/build_tei.py         raw/ -> data/<author>/<work>.xml, metadata.xml, patrologia-latina.xml
scripts/validate.py          Dapytains resolution of both trees, unique refs, text identical to raw
```

## Cleanup stages (run inside `build_tei.py`, code in `scripts/cleanup/`)

| Stage | What it does | Output |
|---|---|---|
| `notes.py` | Parenthetical references (`(Psal. VI)`) not in `<note>` → `<note type="reference">` (grammar learned from the notes already in the source: `--learn` writes `data/note_abbrevs.json`); `(sic)` → `<note type="editorial">`; French/English/German blocks → `<note type="editorial" xml:lang=…>`. Only score ≥ 0.8 is wrapped. | `reports/notes.csv` |
| `hyphen.py` | `po-⏎suimus` → `po<lb break="no"/>suimus` when the joined word is attested in the corpus (`freq.py`). Only ~11 such splits exist, none joined. | `reports/hyphen.csv` |
| `ocr.py` | Word unknown to Collatinus (`colla_known.py`, needs Python ≤ 3.9 + `pycollatinus`) and ≤ 2 occurrences in the corpus, with a known frequent form one OCR-confusion away. Confidence ≥ 0.97 (`AUTO_MIN`) is applied as `<choice><sic>…</sic><corr>…</corr></choice>`; anything else is only listed. Reviewed fixes go in `scripts/cleanup/decisions/ocr_accept.csv` (`token,proposal`). Also reports digits in words, odd symbols, Greek/Latin mixes. | `reports/ocr.csv`, `reports/noise.csv` |
| `footnotes.py` | Footnote calls `(9)` in running text → `<note type="footnote-call" n="9">(9)</note>`. The footnote bodies are not in the MLAT export, only the call numbers. A call must belong to a run `(1),(2),(3)…` (restarting at 1 per page/chapter) in a file with a run of ≥ 4; years `(780)` and enumerations stay untouched. | `reports/footnote_calls.csv` |
| `speakers.py` | Dialogue turns (`PRAESUL.` … `P.`, `AUG.`/`JUL.`, `MAG.`/`DISC.`) → `<sp who="#id"><speaker>…</speaker>…</sp>`, speakers declared in `profileDesc/particDesc/listPerson`; abbreviations merged into the full label of the same file. Needs two dominant speakers, alternating turns, no structural labels (`VERS`, `PARS`, Roman numerals, calendar…). | `reports/speakers.csv` |

Refresh the lexicons (after a data change): `python3 scripts/cleanup/freq.py && .venv-colla/bin/python scripts/cleanup/colla_known.py`.
`scripts/validate.py` accepts only these differences from the raw text: a joined line-end hyphen and the `<corr>` of a `<choice>`.

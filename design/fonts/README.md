# Bundled fonts

The book ships two small variable-font subsets in this directory:

- `NotoSerifCJKjp-WACSS.otf` — Noto Serif CJK JP 2.003, used for the cover kanji and serif text.
- `NotoSansCJKjp-WACSS.otf` — Noto Sans CJK JP 2.004, used where Typst falls back from the sans family to a CJK face.

Both contain only the characters used by the specification, so the PDFs do not depend on
Japanese fonts installed on the build machine. Both are licensed under the SIL Open Font
License 1.1; see `OFL.txt`.

Book builds pass `--font-path design/fonts` to Typst. To regenerate the subsets, update the
character list from the source and generated files, then subset the JP face of each variable
font collection with `fonttools`:

```sh
pyftsubset NotoSerifCJK-VF.otf.ttc --font-number=0 \
  --text-file=chars.txt --output-file=NotoSerifCJKjp-WACSS.otf \
  --layout-features='*' --no-hinting --name-IDs='*'
pyftsubset NotoSansCJK-VF.otf.ttc --font-number=0 \
  --text-file=chars.txt --output-file=NotoSansCJKjp-WACSS.otf \
  --layout-features='*' --no-hinting --name-IDs='*'
```

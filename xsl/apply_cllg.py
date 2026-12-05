"""Apply patrologia-to-cllg.xsl to the texts of data/ (metadata.xml files are skipped).

    python xsl/apply_cllg.py data out/cllg            # every text
    python xsl/apply_cllg.py data out/cllg --failing  # only the texts the CLLG profile rejects (they contain emph, choice, table...)

Validate the result with the Fabliaux checks:  python <fabliaux>/scripts/validate.py out/cllg --quiet
"""
import argparse
from pathlib import Path

import saxonche

XSL = Path(__file__).resolve().parent / "patrologia-to-cllg.xsl"
TRIGGERS = ("<emph", "<choice", "<table", "<app", "<cit", "<s>", "<s ")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("src")
    ap.add_argument("out")
    ap.add_argument("--failing", action="store_true", help="only texts containing a non-profile element")
    a = ap.parse_args()
    src, out = Path(a.src), Path(a.out)
    files = [f for f in sorted(src.rglob("*.xml")) if f.name != "metadata.xml"]
    if a.failing:
        files = [f for f in files if any(t in f.read_text(encoding="utf8") for t in TRIGGERS)]
    with saxonche.PySaxonProcessor(license=False) as proc:
        exe = proc.new_xslt30_processor().compile_stylesheet(stylesheet_file=str(XSL))
        for f in files:
            o = out / f.relative_to(src)
            o.parent.mkdir(parents=True, exist_ok=True)
            exe.transform_to_file(source_file=str(f), output_file=str(o))
    print(f"{len(files)} texts transformed into {out}")


if __name__ == "__main__":
    main()

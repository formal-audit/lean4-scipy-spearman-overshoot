"""Check theorem coverage, audit imports, manuscript labels and file links."""

from pathlib import Path
import json
import re
import tomllib

ROOT = Path(__file__).resolve().parents[1]
CONFIG = ROOT / "Palomar"
LIB = tomllib.loads((ROOT / "lakefile.toml").read_text())["lean_lib"][0]["name"]


def require(test, message):
    if not test:
        raise SystemExit(message)


def main():
    settings = json.loads((CONFIG / "comparator.json").read_text())
    names = settings["theorem_names"]
    require(len(set(names)) == len(names) and names, "Invalid theorem targets")
    require(set(settings["permitted_axioms"]) == {
        "propext", "Quot.sound", "Classical.choice"
    } and settings["enable_nanoda"], "Unexpected Comparator configuration")
    definitions = (ROOT / LIB / "Defs.lean").read_text()
    results = (ROOT / "docs/results.md").read_text()
    for entry in ("challenge_module", "solution_module"):
        target = ROOT / (settings[entry].replace(".", "/") + ".lean")
        text = target.read_text()
        goals = re.findall(r"^theorem (\w+)\b", text, re.M)
        require("namespace "+LIB+"Challenge\n" in text, f"Namespace in {target}")
        require([LIB+"Challenge."+g for g in goals] == names, f"Targets in {target}")
        for goal in goals:
            require("`"+goal+"`" in results, f"Unmapped theorem {goal}")
        if entry == "challenge_module":
            require(text.startswith(definitions), "Challenge definitions differ")
            require(len(text.splitlines()) <= 1000 and len(text.encode()) <= 102400,
                    "Challenge size")
    metadata = (CONFIG / "formalization.yaml").read_text()
    alignment = re.findall(r'^    - source: "([^"]+)"\n      lean: (\S+)\n'
                           r'      module: (\S+)\n      status: proved$', metadata, re.M)
    require([(n, m) for _, n, m in alignment] == [
        (n, settings["solution_module"]) for n in names
    ], "Alignment differs from Comparator")
    paper = (ROOT / "docs/paper/main.tex").read_text()
    labels = re.findall(r"\\label\{(thm:[^}]+)\}", paper)
    require(len(labels) == len(set(labels)), "Repeated manuscript label")
    require(set(labels) == {l for l, _, _ in alignment}, "Manuscript alignment")
    require(paper.count(r"\begin{theorem}") == len(labels)
            == paper.count(r"\begin{proof}"), "Manuscript proof coverage")
    audit = (ROOT / "scripts/Audit.lean").read_text()
    modules = {LIB, "Palomar.Solution"} | {
        str(p.relative_to(ROOT).with_suffix("")).replace("/", ".")
        for p in (ROOT / LIB).rglob("*.lean")
    }
    require(set(re.findall(r"^import all (.+)$", audit, re.M)) == modules,
            "Axiom audit imports")
    observed = (ROOT / "docs/results/axioms.txt").read_text()
    require(set(re.findall(r"^(\w+\.\w+) uses ", observed, re.M)) == set(names),
            "Recorded axiom audit differs from Comparator")
    for module in modules:
        text = (ROOT / (module.replace(".", "/") + ".lean")).read_text()
        require(text.startswith("module\n"), "Missing module header in "+module)
        require(not re.search(r"\b(sorry|admit|axiom|native_decide|implemented_by)\b", text),
                "Unexpected proof escape in "+module)
    for path in [ROOT / "README.md", *(ROOT / "docs").rglob("*.md")]:
        for href in re.findall(r"\]\(([^)]+)\)", path.read_text()):
            rel = href.split("#", 1)[0]
            if rel and "://" not in rel:
                require((path.parent / rel).exists(), f"Broken link in {path}: {href}")
    print("Verified proof map, metadata alignment, audit coverage and local links")


if __name__ == "__main__":
    main()

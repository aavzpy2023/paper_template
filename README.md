<div align="center">

# 📑 paper-template

### One manuscript, several journal layouts, and no number ever typed by hand.

![License](https://img.shields.io/badge/license-MIT-yellow)
![LaTeX](https://img.shields.io/badge/LaTeX-latexmk-008080?logo=latex&logoColor=white)
![Python](https://img.shields.io/badge/python-3.10%2B-3776AB?logo=python&logoColor=white)
![Dependencies](https://img.shields.io/badge/deps-stdlib%20only-brightgreen)
![Layouts](https://img.shields.io/badge/layouts-Springer%20%C2%B7%20Elsevier%20%C2%B7%20supplementary-blueviolet)

**[Use this template →](https://github.com/aavzpy2023/paper_template/generate)**

<img src=".github/assets/layouts.png" alt="The same manuscript built as a reading copy, a Springer sn-jnl layout and an Elsevier cas-sc layout" width="100%">

<sub>The same <code>sections/</code> and the same generated numbers, built three ways by one <code>./build.sh</code>.</sub>

</div>

---

## Why

A number typed into the text stops being true the moment the analysis is re-run, and nobody notices. A journal
change means copying the manuscript into another class and maintaining two versions of it. Both problems disappear
when each fact lives in exactly one place:

| What | Lives once in | Written by |
|---|---|---|
| 💡 The argument: question, contribution, claims, target, decisions | `paper_idea.md` | you, with your writing agent |
| ✍️ The text | `sections/` | you |
| 🔢 Every number, table and figure | `latex/`, `figures/` | a script in `scripts/` |
| 👥 Title, authors, e-mails, ORCIDs, CRediT roles | `sections/manuscript_metadata.tex` | you, once |
| 🏛️ How a publisher arranges all of it | one root `.tex` per journal | copied from `templates/documents/` |

## Features

- 🔢 **No hand-typed results.** Scripts write every value as a LaTeX macro; the text names the macro.
- 🛑 **Stale numbers fail the build.** `scripts/11_check_manuscript.py` follows every `\input` from each root
  document and fails if the text names a macro or figure that no script produced.
- 🏛️ **Journal layouts are add-ons, not forks.** Springer Nature (`sn-jnl`) and Elsevier (`cas-sc`/`cas-dc`) are
  ready; a new journal is one file, and nothing in `sections/` changes.
- 📖 **A reading copy you can actually read.** `paper.tex` keeps figures and tables next to the text that cites
  them, whatever journal you end up with.
- 🧪 **Structural tests.** `pytest` checks that the manuscript stays portable, the metadata is stated once, and
  every layout prints every declaration.
- 🧹 **A clean root.** Auxiliary files stay in `build/`; only the PDFs are copied back.

## Quick start

Click **[Use this template](https://github.com/aavzpy2023/paper_template/generate)**, or:

```bash
git clone https://github.com/aavzpy2023/paper_template my-paper
cd my-paper && rm -rf .git && git init
bash ./build.sh        # paper.pdf, before a word has been written
```

**Requirements:** a TeX distribution with `latexmk` (TeX Live includes it, plus the Elsevier class), Python 3.10+
with the standard library only, and `pytest` to run the tests.

## How it works

```mermaid
flowchart LR
    D["📂 data/"] --> S["🐍 scripts/NN_step.py"]
    S --> L["🔢 latex/*_variables.tex<br/>macros and tables"]
    S --> F["📊 figures/"]
    T["✍️ sections/*.tex<br/>text, by hand"] --> R
    L --> R["📑 paper.tex<br/>paper_springer.tex<br/>paper_elsevier.tex"]
    F --> R
    R --> B["⚙️ ./build.sh"] --> P["📄 PDFs"]
    C["🛑 11_check_manuscript.py"] -. "fails on an undefined macro" .-> R
```

A script computes a value, writes it as a macro, and the text names the macro:

```python
from papertools.latex import format_macros
write(os.path.join(LATEX_DIR, "07_variables.tex"),
      format_macros({"MorganRTwoMean": f"{score:.3f}"}, header="Written by scripts/07_....py"))
```

```latex
Morgan fingerprints reached $R^2 = \MorganRTwoMean$.
```

Then, before every submission:

```bash
python scripts/11_check_manuscript.py
```

Macro names hold letters only, so `R2` is spelled `RTwo`. `papertools.latex.newcommand` raises rather than writing a
name that would not compile.

## Writing a new paper

Edit in this order:

0. **`paper_idea.md`**: the question, the contribution in one sentence, the claims and the evidence behind each,
   the target venue. Keep it current as the work goes: it records what the paper argues and why each decision was
   taken, so the next session (yours or an agent's) starts from there instead of from the chat history.
1. **`sections/manuscript_metadata.tex`**: title, authors, e-mails, ORCIDs, CRediT roles, affiliation. This is the
   only file in the project that holds any of them. A test fails if another file repeats a family name, an e-mail or
   an ORCID.
2. **`sections/06_1_Data_Available.tex`, `06_3_Funding.tex`, `06_5_Acknowledgements.tex`**: the three declarations
   that carry real text. The other three are standard and usually stay as they are.
3. **`sections/01Introduction.tex` … `05Conclusions.tex`**: the manuscript. Rename and renumber them freely; the
   order of `sections/manuscript_body.tex` is the order of the paper.
4. **`scripts/`**: one script per analysis step, numbered in the order they run. Each one ends by writing its
   results to `latex/<step>_variables.tex`, and `sections/manuscript_variables.tex` lists those files.
   `scripts/99_demo_variables.py` is the smallest complete example; delete it once a real step exists.
5. **`references.bib`**: replace the example entry.
6. **`sections/00abstract.tex` and `00keywords.tex`**: last.

## Journal layouts

`paper.tex` is the document you write and review in: plain `article`, figures and tables next to the text that
cites them. It is not a submission layout. A publisher's class deliberately collects the figures at the end, which
is right for a submission and useless for reading a draft.

**When a journal appears**, copy its layout into the root and build:

```bash
cp templates/documents/paper_springer.tex .     # or paper_elsevier.tex, or supplementary.tex
bash ./build.sh
```

| Layout | Class | Notes |
|---|---|---|
| `paper_springer.tex` | `sn-jnl` | Springer Nature. Class and `.bst` files vendored in `templates/springer/`. |
| `paper_elsevier.tex` | `cas-sc` | Elsevier single column (`cas-dc` for double). Ships with TeX Live. |
| `supplementary.tex` | `article` | A second PDF that reads the same `latex/`, so its numbers match the paper's. |

`./build.sh` and the tests find every `*.tex` in the root that declares a `\documentclass`, so a new document is
built and checked from the moment it is there; nothing has to be registered. See
[`templates/documents/README.md`](templates/documents/README.md) for what to watch in each.

<details>
<summary><b>Adding a journal that has no layout yet</b></summary>

<br>

It is one file. It supplies the class, the bibliography style, and renderers for four project macros:

```latex
\newcommand{\projtable}[1]{\input{#1}}                        % how a generated table is typeset
\newcommand{\projdeclaration}[2]{\section*{#1}\input{#2}}     % how a declaration gets its heading
\newcommand{\projauthor}[6]{...}                              % initials, given, family, email, orcid, roles
\newcommand{\projauthorcorr}[6]{...}                          % the same, for the corresponding author
```

Then it `\input`s the metadata and the variables and `\input`s `sections/manuscript_body.tex`. Nothing in
`sections/` is touched.

The author renderers exist because no two classes agree: one wants `\author[1]{Name}` with `\ead` and `\credit`
after it and the address as key-value pairs, another wants `\fnm{}`/`\sur{}` split and `\author*` for the
corresponding author, and `paper.tex` wants one `\and`-separated line. The facts are stated once; each class
arranges them its own way.

</details>

## Building

```bash
bash ./build.sh                 # every root .tex that declares a \documentclass
bash ./build.sh paper           # just that one
```

Auxiliary files stay in `build/`; only the PDFs are copied to the root, where they are versioned. Everything goes
through `latexmk` so that `.latexmkrc` applies. Calling `pdflatex` directly litters the root and skips the
bibliography passes. In VS Code, `Ctrl+Shift+B` runs `./build.sh`.

<details>
<summary><b>🖊️ Other editors (TeXstudio, TeXmaker, Emacs, Vim…) and Windows</b></summary>

<br>

Nothing here depends on VS Code: what matters is that the build goes through `latexmk`, started from the
repository root, because that is what reads `.latexmkrc`. An editor that calls `pdflatex` and `bibtex` itself still
builds `paper.tex`, but it scatters auxiliary files over the root and cannot find the vendored Springer class.

- **TeXstudio:** *Options → Configure TeXstudio → Build*, set the *Default Compiler* to **Latexmk** and leave
  automatic compilation off. The PDF is copied to the root, where the internal viewer finds it. SyncTeX data stays
  in `build/`; if forward or inverse search does not work, add `build` to the PDF search paths under
  *Build → Additional Search Paths*.
- **Any other editor:** point its build command at `latexmk -pdf <doc>.tex`, or simply run `bash ./build.sh` from a
  terminal, which also reports the `errors=` and `undefined=` counts.
- Never let an editor build on save while `./build.sh` runs: see the warning below.

**Windows:** `.latexmkrc` uses latexmk's own path separator and copies the PDF in Perl, so a bare `latexmk` works
with TeX Live or MiKTeX. `build.sh` needs bash (Git Bash or WSL); without it, run `latexmk -pdf <doc>.tex` for each
document.

</details>

<details>
<summary><b>⚠️ Why autobuild is off, and what a stale <code>undefined=</code> count means</b></summary>

<br>

The script reports `errors=` and `undefined=` per document, read from TeX's log of the **last** pass. A large
`undefined=` that no source change explains is almost always a second LaTeX process compiling the same document (an
editor building on save): it leaves a newer `build/<doc>.pdf`, latexmk then considers the document up to date and
skips the final pass, and the stale count persists across rebuilds. Delete `build/<doc>.pdf` and build that one
document alone.

`.vscode/settings.json` sets `latex-workshop.latex.autoBuild.run` to `never` for exactly that reason, and
`.vscode/tasks.json` makes `./build.sh` the default build task. Leave it off: `onFileChange` is what produced the
corrupt PDF described above.

</details>

## Tests

```bash
python -m pytest -q
```

They check the structure, not the science:

- nothing in `latex/` pulls in another file: it holds build products only;
- every document reads the body and the variables from the one list, and none repeats it;
- the lists match what is on disk, and the numbered sections are in reading order;
- every declaration file exists, carries no heading of its own, and is printed by every layout;
- **no file in `sections/` names a publisher or a class**: this is the rule that keeps the manuscript portable, and
  the one that breaks first when a statement is written for a particular journal;
- the metadata holds no class-specific command, every layout defines both author renderers, exactly one author
  corresponds, and the contributions are rendered from the same list rather than written out again.

Add the project's own tests under `tests/`; `tests/papertools/` mirrors `scripts/papertools/`.

<details>
<summary><b>📁 Repository layout</b></summary>

<br>

```text
build.sh                builds every root document. The only way they are built.
.latexmkrc              build/ as output dir, PDF copied to the root, Springer search paths. Read by every latexmk call.
paper_idea.md           what the paper argues and why: claims, target, decisions. Updated as you work.
paper.tex               the document you write and review in.
sections/               the manuscript, by hand. No journal is named here.
latex/                  macros and tables, written by scripts. Never edited.
figures/                figures, written by scripts.
scripts/                one numbered script per step; papertools/ holds the reusable pieces.
data/                   inputs, never written by a script.
results/                CSVs a later step reads.
logs/                   one log per step, written by the scripts. Nothing is run from here.
templates/documents/    root documents to copy into the root when a journal is chosen.
templates/springer/     the vendored sn-jnl class and its bibliography styles.
.vscode/                autoBuild off, and a build task. See the warning under Building.
.github/assets/         the preview image of this README. Safe to delete in your paper.
build/                  auxiliary files; not versioned.
```

`scripts/paths_config.py` decides every path; no script hardcodes one. Set `PAPER_OUT_DIR` to send a second run's
output elsewhere so it cannot overwrite the first.

</details>

## 🧩 Works well with

**[q1-paper-writing](https://github.com/aavzpy2023/q1-paper-writing)**: a free agent skill (Claude Code, Codex,
Cursor and others) that writes and polishes each section of the paper at Q1 standard. It follows this template's
rule: it cites the generated macro instead of typing a value, and `lint_prose.py --numbers` flags any decimal or
percentage typed by hand. It also reads `paper_idea.md` before writing and keeps it current with each decision you
settle.

**[ClaudeBrain](https://github.com/aavzpy2023/ClaudeBrain)**: archives every Claude Code session word for word, on
every computer, and makes it searchable. `paper_idea.md` records what the paper decided; ClaudeBrain keeps how and
why. When a reviewer asks why a sample was excluded or a threshold chosen, `claude-brain blame scripts/07_step.py`
lists the sessions that changed that step and the request behind each change, and asking for a report on the
project gives you the history to answer from.

The template makes sure the numbers are right. The skill makes sure the prose around them is. ClaudeBrain remembers
why they are what they are.

## License

[MIT](LICENSE). The vendored Springer Nature class in `templates/springer/` is distributed under the
[LaTeX Project Public License](https://www.latex-project.org/lppl/).

# rangelog

Shooting range log and ammo purchase log for LaTeX.

`rangelog` typesets the notes people keep when they shoot: a session header
(date, range, firearm), a shots table with a round count, an ammo purchase
table that sums rounds and cost, a cost-per-round calculator, and a caliber
helper that turns a short alias such as `556` into `5.56x45mm NATO`. All
arithmetic is done with `expl3` floating point while the document is typeset.

- Version 0.1.0, 2026-11-30
- License: LPPL 1.3c
- Author and maintainer: GunsNPrices, <app@gunsnprices.com>
- Repository: <https://github.com/gunsnprices/latex-rangelog>

Current ammunition prices for every caliber in the package can be compared
at [gunsnprices.com](https://gunsnprices.com), for example
[9mm](https://gunsnprices.com/ammo/handgun-ammo/9-19mm-parabellum) or
[5.56 NATO](https://gunsnprices.com/ammo/rifle-ammo/5-56-45mm-nato). Public
data sets and client libraries are listed at
<https://gunsnprices.com/developers>.

## Quick start

```latex
\documentclass{article}
\usepackage{rangelog}
\begin{document}

\rangesession[Indoor, 25 yd]{2026-11-30}{Pine Ridge Range}{Glock 19}
\begin{shots}
  \shot{9mm}{50}{2.5 in}{115 gr FMJ, warm-up}
  \shot{9mm}{100}{1.8 in}{124 gr, slow fire}
\end{shots}

\section*{Ammo purchases}
\begin{ammolog}[\small]
  \ammopurchase{2026-11-02}{9mm}{Local shop}{500}{129.99}
  \ammopurchase{2026-11-15}{556}{Online}{1000}{419.00}
\end{ammolog}

A 50-round box of 9mm at \$18.99 costs \costperround{18.99}{50}.
\rangelogfooter
\end{document}
```

## Commands

| Command | What it does |
|---|---|
| `\rangesession[notes]{date}{range}{firearm}` | Session header; steps the `rangesession` counter |
| `\begin{shots} \shot{caliber}{rounds}{group}{notes} ... \end{shots}` | Shots table with a total row |
| `\roundsfired` | Rounds logged with `\shot` so far |
| `\begin{ammolog} \ammopurchase{date}{caliber}{store}{rounds}{price} ... \end{ammolog}` | Purchase table: price, cost per round, totals |
| `\roundsbought` | Rounds logged with `\ammopurchase` so far |
| `\costperround{price}{rounds}` | `$0.38/rd` (expandable; arguments are `l3fp` expressions) |
| `\costperroundvalue{price}{rounds}` | `0.38` |
| `\rangelogmoney{amount}` | `$3.50` |
| `\caliber{alias}` | Normalized name: `\caliber{9x19}` gives `9mm Luger (9x19mm)` |
| `\calibertype{alias}`, `\caliberurl{alias}`, `\caliberlink{alias}` | Type (handgun, rifle, rimfire, shotgun), price-page address, linked name |
| `\IfCaliberKnownTF{alias}{true}{false}` | Branch on whether the alias is known |
| `\rangelogaddcaliber{key}{name}{type}{url}`, `\rangelogaddcaliberalias{alias}{key}` | Add your own calibers and aliases |
| `\rangelogfooter` | Thin rule and a small "Ammo prices: gunsnprices.com" line |
| `\rangelogsetup{...}` | Keys `currency`, `per-round`, `notes-width`, `caliber-links`, `footer` |

Aliases are matched after lower-casing and dropping everything except letters
and digits, so `9mm`, `9x19`, `9mm Luger` and `9MM LUGER` are the same key, as
are `30-06`, `.30-06` and `3006`. 64 calibers ship with the package: 9mm, .45
ACP, .40 S&W, .380 ACP, 10mm, .357 Magnum, .38 Special, .44 Magnum, .22 LR, .22
WMR, .17 HMR, 5.56 NATO, .223, 7.62x39, 7.62x51, .308, .300 BLK, 6.5 Creedmoor,
6.5 Grendel, 6.5 PRC, .30-06, .30-30, .243, .270, 7mm-08, 7mm Rem Mag, .300 Win
Mag, .338 Lapua, .50 BMG, 12, 16, 20, 28 and 10 gauge, .410 and more. The full
list is in the documentation.

## Files

- `rangelog.dtx`: source and documentation
- `rangelog.ins`: docstrip installer (`latex rangelog.ins` produces `rangelog.sty`)
- `rangelog.pdf`: documentation, built from `rangelog.dtx`
- `example/rangelog-example.tex`: a complete example document
- `ctan-build.sh`: builds everything and the CTAN upload archives

## Installation

Run `latex rangelog.ins` and put `rangelog.sty` where TeX finds it (for
example `texmf/tex/latex/rangelog/`), or install the package from CTAN with
your distribution's package manager once it is listed there. The package
needs LaTeX 2020-10-01 or later with `expl3`, `booktabs` and `array`, all part
of every current TeX distribution.

## License

Released under the LaTeX Project Public License, version 1.3c or later. See
the `LICENSE` file and the header of `rangelog.dtx`.

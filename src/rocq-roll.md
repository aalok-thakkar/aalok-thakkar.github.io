---
layout: layouts/short-course.njk
description: "Rocq & Roll: an introduction to interactive theorem proving in Rocq at the FP Launchpad PL Winter School 2026, IIT Madras, 7–11 December 2026."
title: "Aalok Thakkar: Rocq & Roll"
heading: Rocq & Roll
section: Teaching
accent: saffron
contentClass: single-wide
artwork:
  src: /webpage_files/artwork/jamini.png
  # Smaller copy for browsers that read WebP; src stays the fallback.
  webp: /webpage_files/artwork/jamini.webp
  alt: Jamini Roy, Krishna and Balaram (1963)
  caption: Jamini Roy, *Krishna and Balaram* (1963)
notes:
  url: /rocq-roll.pdf
  label: Lecture notes
  description: 53 pages, PDF. Begins with a pre-reading chapter for before the first lecture.
schedule:
  days:
    - day: Monday, 7 December
      sessions:
        - { n: 1, time: "09:00–10:20", topic: "Introduction to Rocq: definitions, functions and proofs", slides: "[PDF](/rocq-roll/lecture-1.pdf)", files: "[basics.v](/rocq-roll/basics.v)" }
        - { n: 2, time: "14:00–15:20", topic: "Inductive types, recursive functions and proofs by induction", slides: "[PDF](/rocq-roll/lecture-2.pdf)", files: "[formulas.v](/rocq-roll/formulas.v), [induction.v](/rocq-roll/induction.v), [`_RocqProject`](/rocq-roll/_RocqProject)" }
    - day: Tuesday, 8 December
      sessions:
        - { n: 3, time: "15:40–17:00", topic: "The simply typed lambda calculus in Rocq", slides: "[PDF](/rocq-roll/lecture-3.pdf)", files: "[stlc.v](/rocq-roll/stlc.v)" }
    - day: Wednesday, 9 December
      sessions:
        - { n: 4, time: "09:00–10:20", topic: "Progress, preservation and type safety", slides: "[PDF](/rocq-roll/lecture-4.pdf)", files: "[safety.v](/rocq-roll/safety.v)" }
---

An introduction to interactive theorem proving in Rocq, taught by Aalok Thakkar and [TVH Prathamesh](https://krea.edu.in/about/faculty/sias/prathamesh-t-v-h/) at the [FP Launchpad PL Winter School 2026](https://fplaunchpad.org/winter-school-2026/), IIT Madras, 7–11 December 2026.

The course starts with definitions, functions and proofs, moves to inductive types and proofs by induction, and ends with a formalisation of the simply typed lambda calculus and a proof of its type safety. Proofs are written in standard Rocq tactic style.

Familiarity with propositional and first-order logic is recommended. Bring a laptop set up as described below.

## Setup

Install the [Rocq Platform](https://rocq-prover.org/install), release `2026.07.0` (pick `9.1~2026.01`). On macOS and Windows, use the binary installer; on Linux, install via opam:

```
opam repo add rocq-released https://rocq-prover.org/opam/released
opam install rocq-prover rocq-stdpp
```

The code for Chapter 5 of the [lecture notes](/rocq-roll.pdf) needs **stdpp 1.13**, which the 9.1 bundle ships. The older 9.0 bundle only carries stdpp 1.12, under which the type-safety proofs will not compile (lemmas were renamed; for example `lookup_insert_eq` was `lookup_insert`). If you have already installed 9.0, either switch to the 9.1 bundle or upgrade stdpp alone with `opam install rocq-stdpp.1.13.0`.

You also need an editor that talks to Rocq: [VS Code with VsRocq](https://marketplace.visualstudio.com/items?itemName=maximedenes.vscoq), or Emacs with [Proof General](https://proofgeneral.github.io/). Step through the `Theorem test : 2 + 2 = 4` snippet in Section 1.1 of the notes before the first lecture to confirm your setup.

### Working in the browser

A local installation is preferable: it works offline and responds faster. If you cannot install Rocq, the exercise files are on GitHub at [aalok-thakkar/rocq-roll-student](https://github.com/aalok-thakkar/rocq-roll-student), set up to run in GitHub Codespaces, which opens VS Code with Rocq, stdpp and VsRocq in a browser tab.

1. Open [this link](https://codespaces.new/aalok-thakkar/rocq-roll-student?quickstart=1) and sign in with a GitHub account. Free accounts include a monthly allowance of Codespaces hours. The first start takes a few minutes.
2. When VS Code asks whether you trust the authors of the files in this folder, choose **Trust Folder & Continue**. Rocq does not run until you do.
3. Open `Basics/start.v` and click at the end of a line inside a proof: the **Rocq Goals** panel shows the goal at that point. If an empty pane takes the right side of the window, close it with Ctrl+Alt+B (Option+Cmd+B on macOS).
4. When you finish, stop the codespace from the **Codespaces** button at the bottom left, so that it does not use up your hours.

The lecture files are added to the folders `Lecture-1` to `Lecture-4` as the course goes on. To fetch them, run `git pull` in the terminal of the codespace.

## Schedule and Lectures

The following is a *tentative* schedule, following the [school timetable](https://fplaunchpad.org/winter-school-2026/). All lectures are in CS15, Department of CSE, IIT Madras, and last 80 minutes, including questions. Times are IST.

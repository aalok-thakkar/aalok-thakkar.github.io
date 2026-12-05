---
layout: layouts/short-course.njk
description: "Rocq & Roll: an introduction to interactive theorem proving in Rocq at the FP Launchpad PL Winter School 2026, IIT Madras, 7–11 December 2026."
title: "Aalok Thakkar: Rocq & Roll"
heading: Rocq & Roll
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
  description: 41 pages, PDF. Begins with a pre-reading chapter for before the first lecture.
schedule:
  days:
    - day: Monday, 7 December
      sessions:
        - { n: 1, time: "09:00–10:20", topic: "Introduction to Rocq: definitions, functions and proofs", files: "[basics.v](/rocq-roll/basics.v)" }
        - { n: 2, time: "14:00–15:20", topic: "Inductive types, recursive functions and proofs by induction", files: "[induction.v](/rocq-roll/induction.v), [`_RocqProject`](/rocq-roll/_RocqProject)" }
    - day: Tuesday, 8 December
      sessions:
        - { n: 3, time: "15:40–17:00", topic: "The simply typed lambda calculus in Rocq" }
    - day: Wednesday, 9 December
      sessions:
        - { n: 4, time: "09:00–10:20", topic: "Progress, preservation and type safety" }
---

An introduction to interactive theorem proving in Rocq, taught by Aalok Thakkar and [TVH Prathamesh](https://krea.edu.in/about/faculty/sias/prathamesh-t-v-h/) at the [FP Launchpad PL Winter School 2026](https://fplaunchpad.org/winter-school-2026/), IIT Madras, 7–11 December 2026.

The course starts with definitions, functions and proofs, moves to inductive types and proofs by induction, and ends with a formalisation of the simply typed lambda calculus and a proof of its type safety. Proofs are written in the SSReflect proof language.

**Before the first lecture:** bring a laptop with Rocq 9.0 and the stdpp library installed. Familiarity with propositional and first-order logic is recommended.

## Schedule and Lectures

The following is a *tentative* schedule, following the [school timetable](https://fplaunchpad.org/winter-school-2026/). All lectures are in CS15, Department of CSE, IIT Madras, and last 80 minutes, including questions. Times are IST.

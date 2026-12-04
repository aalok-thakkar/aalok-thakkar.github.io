---
layout: layouts/course-page.njk
description: "Textbooks and reading list for Data Structures and Algorithms, Monsoon 2026."
pageName: Resources
heading: "Resources and Reading List:"
artwork:
  src: ./queue.webp
  alt: Aleksey Sundukov, Queue (1986)
  caption: Aleksey Sundukov, *Queue* (1986)
  width: 350
---

The course does not follow a single textbook. The following six works will be drawn on throughout the semester.

- Thomas H. Cormen, Charles E. Leiserson, Ronald L. Rivest, and Clifford Stein. *Introduction to Algorithms*. 4th ed., MIT Press, 2022.
- Donald E. Knuth. *The Art of Computer Programming, Volume 1: Fundamental Algorithms*. 3rd ed., Addison-Wesley, 1997.
- Donald E. Knuth. *The Art of Computer Programming, Volume 3: Sorting and Searching*. 2nd ed., Addison-Wesley, 1998.
- Chris Okasaki. *Purely Functional Data Structures*. Cambridge University Press, 1998.
- Robert Sedgewick and Kevin Wayne. *Algorithms*. 4th ed., Addison-Wesley, 2011.
- Niklaus Wirth. *Algorithms + Data Structures = Programs*. Prentice-Hall, 1976.

<span class="bold-text">Visualisations</span>: These interactive sites are useful for building intuition about how data structures and algorithms behave over time.

- [Data Structure Visualizations](https://www.cs.usfca.edu/~galles/visualization/Algorithms.html) (David Galles, University of San Francisco)
- [VisuAlgo](https://visualgo.net/en) (Steven Halim, NUS)
- [CS Visualizer](https://cs-visualizer.com/)

<span class="bold-text">Lecture Videos</span>: A complementary video series on algorithms.

- [6.006: Introduction to Algorithms](https://ocw.mit.edu/courses/6-006-introduction-to-algorithms-spring-2020/video_galleries/lecture-videos/) (Erik Demaine, Jason Ku, and Justin Solomon, MIT OpenCourseWare, Spring 2020)

<span class="bold-text">OCaml</span>: For learning the language we will use in class.

- [Functional Programming with OCaml](https://onlinecourses.nptel.ac.in/e-learning/preview/noc26_cs90) (KC Sivaramakrishnan, IIT Madras; NPTEL / SWAYAM)
- [OCaml Programming: Correct + Efficient + Beautiful](https://courses.cs.cornell.edu/cs3110/2021sp/textbook/intro/ocaml.html) (Michael R. Clarkson et al., Cornell CS 3110 textbook)
- [Real World OCaml](https://dev.realworldocaml.org/) (Anil Madhavapeddy, Yaron Minsky, and Jason Hickey)

<span class="bold-text">Setting up OCaml</span>: Install the OCaml compiler, the [`opam`](https://opam.ocaml.org/) package manager, and the [`dune`](https://dune.build/) build system. The [official install guide at ocaml.org/install](https://ocaml.org/install) covers macOS, Linux, and Windows. Once `opam` is installed, run `opam init`, then `opam install dune utop` to get the interactive top-level and the build tool used throughout the course.

---
layout: layouts/course-home.njk
description: "Data Structures and Algorithms (CS-2212-1), Monsoon 2026: course logistics, teaching staff and links."
artwork:
  src: ./AlmondBlossoms.jpg
  alt: Vincent van Gogh, Almond Blossoms (1890)
  caption: Vincent van Gogh, *Almond Blossoms* (1890)
  width: 350
logistics:
  - [Course Code, CS-2212-1]
  - [Credits, "4"]
  - [Classes, "Tuesdays and Thursdays, 8:30am"]
  - [Classroom, TBD]
  - [Teaching Staff, "[Satpreet Makhija](mailto:satpreet.makhija@ashoka.edu.in) (teaching fellow); [Vaani Goenka](mailto:vaani.goenka_ug2024@ashoka.edu.in) and Saanvi Gopalka (teaching assistants)"]
links:
  - { label: Course Outline and Seminars, url: ./lectures.html }
  - { label: Resources and Reading List, url: ./resources.html }
---

<span class="bold-text">Course Description</span>:

Niklaus Wirth titled his 1976 book *Algorithms + Data Structures = Programs*, an equation as close to a definition of our discipline as we are likely to get. Computing is, in no small part, the art of choosing well between these intertwined halves. But the equation, taken at face value, is misleading in its symmetry. It suggests that the two summands are independent contributions, to be developed in parallel and combined at the end. They are not. The choice of data structure is, more often than not, the choice of algorithm in disguise: settle the representation, and the procedure is half-written before you have begun.

This course begins from that unity. Data structures and algorithms are not two subjects placed side by side, but two perspectives on the same act of thought: the organization of information and the transformations that organization permits.

From there, we turn to a disunity: the separation of interface (what a thing does, its purpose) from implementation (what a thing is, its form). This separation is arguably the most revolutionary idea in software engineering. It is what makes large-scale systems possible, what lets us write modular code, reason about one component without holding the rest of the program in our heads, and swap a library for a better one without rewriting the programs that depend on it. The distinction builds on Introduction to Computer Science, where we looked at specifications through pre- and post-conditions. A specification is a contract between a piece of code and its user: the interface states the promise, the implementation keeps it. A discipline that holds these two apart rigorously is a discipline that can build things too large for any single mind to grasp. This separation also gives us the right way to define correctness for a data structure: an implementation is correct when it is faithful to its interface, when the contract is kept.

Finally, we will look at efficiency. Efficiency is never absolute; it is a negotiation among competing costs: time against space, worst case against expected case, the cost of building a structure against the cost of querying it. We will examine different implementations of the same interface and compare them along several axes, including time, memory, ease of design, ease of understanding, and ease of reasoning about correctness. Learning to navigate this space of choices is one of the central intellectual habits this course aims to build.

These three goals, namely unity, separation, and tradeoff, will be pursued through a sequence of structures of increasing subtlety: the linear (lists, arrays, dynamic arrays and the amortized analysis they invite); the hierarchical (abstract data types, binary and balanced search trees, heaps both eager and lazy); the probabilistic (hashing and its theory, skip lists); the string-oriented (tries and range queries); and the relational (graphs and their fundamental traversals). At its core, this course will show you how data can be represented and transformed. It will give you a way of thinking precisely about computation, and hand you the epistemological tools of a computer scientist: the discipline of separating what from how, the habit of analysing before believing, the instinct to ask not whether a thing works but at what cost, and, in the end, the strange and durable pleasure of thinking like one.

<span class="bold-text">A note on languages</span>: I will use OCaml throughout. Its type system makes abstract data types literally abstract, and its blend of functional and imperative styles lets us discuss the tradeoff between sharing and mutation without ideology. That said, the concepts in this course are language-independent, and students are welcome to implement their programs in any of Python, C, C++, Java, OCaml, or Rust. Each teaches something different about the same structure.

<span class="bold-text">Learning Outcomes</span>: By the end of this course, students will be able to:

- <span class="bold-text">Separation of Interface and Implementation:</span> Specify a data structure as an interface, give multiple implementations of it, and establish correctness as fidelity of the implementation to the interface.
- <span class="bold-text">Efficiency and Tradeoffs:</span> Analyze data structures along axes of time, space, worst case, and expected case using asymptotic, amortized, and probabilistic methods, and defend a choice of implementation in context.
- <span class="bold-text">Algorithmic Thinking:</span> Identify the structural features of a problem that admit an efficient solution, design an algorithm that leverages them, and prove its correctness and complexity.
- <span class="bold-text">Programming:</span> Implement the data structures and algorithms of the course in a programming language, and verify their behavior through testing and empirical measurement.

<span class="bold-text">Grading</span>:

1. <span class="bold-text">In-class assessments (42%):</span> Short assessments conducted during regular class hours.
2. <span class="bold-text">Final exam (25%):</span> Comprehensive end-of-semester assessment.
3. <span class="bold-text">Programming tests (16%):</span> Timed practical tests implementing course structures and algorithms.
4. <span class="bold-text">Mid-semester viva (9%):</span> Oral examination on course material at the midpoint of the semester.
5. <span class="bold-text">Daily problems (8%):</span> Short problems set with regular coursework, hosted on Google Classroom.

<span class="bold-text">Grading Rubric</span>:

<table>
  <tbody>
  <tr><th scope="col">Grade</th><th scope="col">Quality Points</th><th scope="col">Faculty Rubric</th></tr>
  <tr><td>A</td><td>4.00</td><td>90–100</td></tr>
  <tr><td>A−</td><td>3.70</td><td>85–89</td></tr>
  <tr><td>B+</td><td>3.30</td><td>80–84</td></tr>
  <tr><td>B</td><td>3.00</td><td>75–79</td></tr>
  <tr><td>B−</td><td>2.70</td><td>70–74</td></tr>
  <tr><td>C+</td><td>2.30</td><td>65–69</td></tr>
  <tr><td>C</td><td>2.00</td><td>60–64</td></tr>
  <tr><td>C−</td><td>1.70</td><td>55–59</td></tr>
  <tr><td>D+</td><td>1.30</td><td>50–54</td></tr>
  <tr><td>D</td><td>1.00</td><td>45–49</td></tr>
  <tr><td>D−</td><td>0.70</td><td>40–44</td></tr>
  <tr><td>F</td><td>0.00</td><td>0–39</td></tr>
  </tbody>
</table>

<span class="bold-text">Attendance</span>: 3 excused absences are allowed in this course lecture. 3 additional excused absences are allowed for sportspersons. Attendance is mandatory. To take a course is to engage with its material, not merely to pass its tests. That said, there are no incentives for attendance and no penalties for absence. You are responsible for your own learning. If you choose to skip a lecture, or cannot attend for any reason, that decision is yours: the consequences, whatever they may be and however they may affect your grade, are yours as well. This course does not offer any accommodations for missed classes or assessments. Class recordings and slides will not be shared.

<span class="bold-text">Policies</span>: From Ashoka's Academic Integrity Policy (MyAshoka → Information and Documents → Office of Academic Affairs): plagiarism (which is a matter of producing academic work that borrows, without acknowledging, from another person's work) is a serious academic offense. All violations of Academic Integrity Policy (including but not limited to plagiarism and the use of AI or other tools) will result in an **F grade** for the course. Please familiarize yourself with the policies and sanctions.

<span class="bold-text">Support</span>: Students are encouraged to reach out to University offices such as the [Office of Learning Support](https://www.ashoka.edu.in/page/office-of-learning-support/), [Ashoka Center for Well-Being](https://acwb.ashoka.edu.in), and [Center for Writing and Communication](https://www.ashoka.edu.in/page/centre-for-writing-and-communication/) for additional support.

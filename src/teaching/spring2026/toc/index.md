---
layout: layouts/course-home.njk
artwork:
  src: ./turing.jpg
  alt: Ai-Da, Portrait of Alan Turing (2024)
  caption: Ai-Da, *Portrait of Alan Turing* (2024)
  width: 350
logistics:
  - [Credits, "4"]
  - [Classes, "Mondays and Wednesdays, 10:10 AM–11:40 AM ([add to your calendar](https://calendar.google.com/calendar/u/0?cid=Y19jbGFzc3Jvb21iMjQ0YjgwMUBncm91cC5jYWxlbmRhci5nb29nbGUuY29t))"]
  - [Classroom, AC-04-LR-009]
  - [Teaching Fellow, "Arnab Ray ([arnab.ray_tf@ashoka.edu.in](mailto:arnab.ray_tf@ashoka.edu.in))"]
  - [Teaching Assistant, "Smayan Agarwal ([smayan.agarwal_ug25@ashoka.edu.in](mailto:smayan.agarwal_ug25@ashoka.edu.in))"]
links:
  - { label: Course Outline and Lectures, url: ./lectures.html }
  - { label: Selection of Practice Problems, url: ./problems.html }
  - { label: Resources and Reading Materials, url: ./resources.html }
---

<span class="bold-text">Course Description</span>: Most computer science courses teach how to compute: how to write programs, implement algorithms, and build systems. This course asks a deeper question: *what is computation?* Different disciplines offer different answers. Logicians understand computation as symbol manipulation ([Gödel, 1931](https://en.wikipedia.org/wiki/On_Formally_Undecidable_Propositions_of_Principia_Mathematica_and_Related_Systems); [Post, 1943](./papers/post.pdf)); mathematicians as the effective evaluation of functions ([Church, 1936](./papers/church.pdf)); linguists as the generation and recognition of grammatical structure ([Chomsky, 1956](./papers/chomsky.pdf)); and engineers as the control of physical processes ([von Neumann, 1945](https://en.wikipedia.org/wiki/First_Draft_of_a_Report_on_the_EDVAC); [Shannon 1948](https://en.wikipedia.org/wiki/A_Mathematical_Theory_of_Communication)).

In CS-3330, we will answer this question as computer scientists: computation is the execution of an abstract machine acting on an input according to unambiguous rules ([Turing, 1936](https://en.wikipedia.org/wiki/Turing%27s_proof)). With this perspective, we will unify the symbolic, functional, linguistic, and physical views of computation, and address three fundamental questions: What can be computed? What can be computed with resource constraints? And what cannot be computed at all?

This course is divided into four modules:

1. **Finite State Systems:** In the first module, we study computation with bounded memory and develop the theory of finite automata and regular languages. We compare different models of computation: deterministic, nondeterministic, and stochastic, as well as finite controllers with bounded data structures. We also introduce the connection between logic, automata, and grammar (and, time permitting, algebra and games), highlighting how simple computational models give rise to rich mathematical characterizations.
2. **Infinite State Systems:** We move beyond finite machines to models with unbounded memory, expressed through stacks, tapes, and other extensible data structures. We examine their grammatical counterparts, such as context-free grammars, and show how these systems capture deeper forms of computational structure. This module clarifies why seemingly different models of general-purpose computation are equivalent in power and presents the Church-Turing Thesis as the unifying principle behind them.
3. **Decidability and Undecidability:** In this module, we study the boundary between solvable and unsolvable problems. Using diagonalization, reductions, and fixed-point arguments, we identify problems that no algorithm can solve. Examples include the Entscheidungsproblem, problems about Turing machines, first-order logic validity, grammar problems, and tiling problems.
4. **Computational Complexity:** When problems can be solved, we examine their time and space complexity, polynomial-time computation, and the notion of intractability. We also discuss the open problem P vs. NP and provide a framework for understanding why some solvable problems remain practically out of reach, and how resource constraints shape the landscape of computation.

**Prerequisites:** The course will require a certain level of maturity, at least at the level of CS-2212 (Data Structures and Algorithms). It is recommended that students also have familiarity with algorithmic concepts, including reductions, at the level of CS-3210 (Design and Analysis of Algorithms).

**Grading:** The grading rubric for this course is as follows:

1. **Assessments (64%):** Four in-class assessments will be held during scheduled class sessions, typically at the end of each module. Each assessment contributes **16%** to the final grade, for a total of **64%**. There are *no make-up or repeat assessments*.
2. **Final Exam (30%):** The final exam, scheduled by the Office of Examination, accounts for **30%** of the final grade. It is intended to provide an opportunity to synthesize and apply all the concepts learned throughout the course.
3. **Daily Exercises (6%):** Students are encouraged to complete **daily exercises** that accompany lectures and readings. These exercises are designed to reinforce key concepts, develop problem-solving abilities, and give hands-on practice with the material. Completion and effort on these exercises account for **6%** of the final grade.
4. **Extra Credit:** If a student loses points on the assessments, they will have the opportunity to revise and resubmit their papers to correct mistakes based on feedback. Successfully addressing the identified issues can earn up to a fourth of the lost points. This is intended as a opportunity to learn from mistakes and refine understanding.

**Audit Requirements:** 40% of the final grade.

**Policies:** Please note the following policies:

- Regular attendance is expected but not mandatory. Students arriving more than 5 minutes late may not enter, to minimize disruption. Eating in class is not allowed, and the use of laptops or cellphones is prohibited unless specifically required for course activities. Students are encouraged to take notes on paper by hand (unless granted an exception by OLS or OAA).
- As outlined in Ashoka's Academic Integrity Policy (see MyAshoka → Information and Documents → Office of Academic Affairs), plagiarism and other violations (including but not limited to unauthorized use of large language models or other generative AI tools) are serious offenses. Any violation will result in a **failing grade (F)** for the course. Please review the policy carefully.

<span class="bold-text">Support</span>: Students are encouraged to reach out to University offices such as the [Office of Learning Support](https://www.ashoka.edu.in/page/office-of-learning-support/), [Ashoka Center for Well-Being](https://acwb.ashoka.edu.in), and [Center for Writing and Communication](https://www.ashoka.edu.in/page/centre-for-writing-and-communication/) for additional support.

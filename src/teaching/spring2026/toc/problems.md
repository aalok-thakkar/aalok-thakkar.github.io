---
layout: layouts/course-problems.njk
pageName: Problems
heading: "Practice Problems:"
artwork:
  src: ./orders.png
  alt: Vera Molnar, Ordres (1974)
  caption: Vera Molnar, *Ordres* (1974)
  width: 350
intro: >-
  The following is a list 100 challenging practice problems. These problems are not graded, but regular submission helps you stay engaged with the material and reinforce the core concepts. You are welcome to discuss them with classmates or the teaching staff and use any resources or tools you find helpful. Their purpose is to support your learning, not evaluate it.
problems:
  - date: Jan 19
    text: "Let n ∈ ℕ. Consider the alphabet {a, b} and define the language L<sub>n</sub> to consist of all words in which the difference between the number of occurrences of a and the number of occurrences of b is divisible by n. Show that for all n, L<sub>n</sub> is regular."
  - date: Jan 20
    text: "Consider a first-order logic specification of a formal language over the alphabet {a, b, c}, with positions in a word as the domain of discourse and unary predicates A(x), B(x), and C(x) indicating that position x contains the symbols a, b, and c, respectively. Let S(x, y) denote that y is the successor of x. Show that the language expressed by the formula: ∀x ( A(x) → ∃y ( S(x, y) ∧ B(y) ) ) is regular. Is every language definable by such a first-order formula regular? Can every regular language over {a, b, c} be expressed using such an FOL formula?"
  - date: Jan 21
    text: "Prove that a DFA accepts an infinite language if and only if its transition graph contains a directed cycle that is both reachable from the initial state and co-reachable (i.e., some accepting state is reachable from it)."
  - date: Jan 22
    text: "Construct, for every n ∈ ℕ, a regular language L<sub>n</sub> such that L<sub>n</sub> has an NFA with at most n states, and every equivalent DFA requires at least 2<sup>n</sup> states. Give a specific language and prove both the upper and lower bounds."
  - date: Jan 23
    text: "Show that every NFA with multiple accepting states can be transformed into an equivalent NFA with exactly one accepting state. Show that every NFA with multiple initial states can be transformed into an equivalent NFA with exactly one initial state."
  - date: Jan 24
    text: "Given a regular language L as a DFA, construct a DFA for the reverse of the language. Show that there is a family of languages L<sub>n</sub> with DFA of size O(n) such that any DFA for the reversed language reverse(L<sub>n</sub>) has size ≥2<sup>n</sup>."
  - date: Jan 25
    text: "For each n≥1, construct regular languages A<sub>n</sub> and B<sub>n</sub> over the alphabet {a,b}such that the DFA for A<sub>n</sub> and B<sub>n</sub> are of size O(n) and any DFA for the concatenation language A<sub>n</sub>B<sub>n</sub> has size ≥2<sup>n</sup>."
  - date: Jan 26
    text: "Prove that the language of a unary NFA is a finite union of arithmetic progressions (i.e., ultimately periodic)."
  - date: Jan 27
    text: "A synchronizing word is a an input to the DFA that sends any state of the DFA to one and the same state. That is, w ∈ Σ* such that there exists a state q*, for all states q, δ(q, w) = q*. Design an algorithm to determine if a given DFA has a synchronizing word. Hint: Use subset construction for a naive algorithm."
  - date: Jan 28
    text: "Consider L<sub>n</sub> from Jan 19. Show that the intersection of all L<sub>p</sub>, taken over every prime number p, is exactly the set of all words in which the number of occurrences of a is equal to the number of occurrences of b."
  - date: Jan 29
    text: "Prove the pumping lemma: Let L be a regular language. Then there exists a constant p ( such that every word w in L with length at least p can be written as w = xyz, where |xy| ≤ p, |y| ≥ 1, and for all k ≥ 0, the word xy<sup>k</sup>z is also in L."
  - date: Jan 30
    text: "Let p(n) be a polynomial with integer coefficients such that p(n) ≥ 0 for all n ∈ ℕ. Consider the unary language L<sub>p</sub> = { a<sup>p(n)</sup> : n ∈ ℕ }. Prove that L<sub>p</sub> is regular if and only if the polynomial p is at most linear."
  - date: Jan 31
    text: "Over the alphabet {a,b,c}, define L = { a b<sup>n</sup> c<sup>n</sup> : n ≥ 0 } ∪ { a<sup>k</sup> w : k ≥ 2 and w ∈ {a,b,c}*}. Show that L is not regular and yet it satisfies the pumping lemma (Jan 29 problem)."
  - date: Feb 1
    text: "Over the alphabet {a, b}, consider the set of all words in which the number of occurrences of a is equal to the number of occurrences of b. Show that this language is not regular. Using the answers of problems from Jan 19, Jan 28, and Feb 1, arrive at a contradiction to the claim that there are finitely many prime numbers."
  - date: Feb 2
    text: "Let Σ be a finite alphabet and let L ⊆ Σ* be a language (not necessarily regular). Let M be the set of equivalence classes induced by the Myhill-Nerode relation (for w ∈ Σ*, let [w] denote its equivalence class). Define a binary operation on M by: [x] ⋅ [y] = [xy]. Prove that (M, ⋅, [ε]) is a well defined monoid."
  - date: Feb 3
    text: "A language L is recognised by a monoid M if there exists a monoid homomorphism φ:Σ* → M and a subset F⊆M such that L=φ^(-1)(F). Equivalently, L consists exactly of those words whose image under φ lies in F. Prove that a language is regular if and only if it is recognised by a finite monoid."
  - date: Feb 4
    text: "Let L be a language (not necessarily regular). Define L* to be the set of all finite concatenations of zero or more strings from L, that is L* = {w<sup>k</sup> : k ∈ ℕ }. Show that if L is a regular language, then L* is also a regular language. Show that the converse is not true."
  - date: Feb 5
    text: "Fix a finite alphabet with a total order and the induced lexicographic order on words (≤). For a language L, its lexicographic downward closure ↓L = { w : ∃u ∈ L with w ≤ u }. Show that ↓L is regular when L is regular."
  - date: Feb 6
    text: "Given regular expressions r, s, give a direct inductive proof that L(r) ∩ L(s) is regular without invoking automata."
  - date: Feb 7
    text: "Given k ∈ ℕ (k > 0), consider the strings representing the binary encoding of numbers divisible by k. Show that any deterministic finite automaton recognizing this language must have at least k states."
  - date: Feb 8
    text: "Let p be a polynomial with natural number coefficients and degree at least two. Consider the language consisting of all strings whose length is equal to p(n) for some natural number n. Use the Myhill–Nerode theorem to show that this language is not regular."
  - date: Feb 9
    text: "Construct a weighted automaton over the real numbers with a single symbol alphabet {a} that generates a geometric distribution over strings. The automaton should assign weight (1 − α) α^k to the string a^k (for a parameter α). Now consider a generalisation, denoted D(α, m, c). This distribution assigns weight (1 − α) α^k to strings of the form a^(mk + c), and assigns weight 0 to all other strings (that is, strings whose length is not congruent to c modulo m). Show that this generalised distribution can also be represented by a weighted automaton."
  - date: Feb 10
    text: "Create a weighted automaton over the real numbers with a single symbol alphabet {a} that maps a^n to n. Show that no deterministic weighted automata (that is an automata where every state has at most one outgoing transition labelled a, or where every word has a unique run) over reals can express this function."
  - date: Feb 11
    text: "Consider languages R, S, and T (not necessarily regular). Show that (i) {ε}+R·R* = R*, (ii) R·R* = R·R*, and (iii) if X=(R·X) ∪ S then X=R*·S. If Y = (R·Y) ∪ (S·Y) ∪ T, what does it imply about Y?"
  - date: Feb 12
    text: "Let L be a language (not necessarily regular) over a singleton alphabet Σ = {a}. Show that L* is regular."
  - date: Feb 13
    text: "If r is a regular expression, Consider a new operation <span class=\"overline\">r</span> to denote its complement. That is L(<span class=\"overline\">r</span>) = Σ* \\ L(r). Regular expressions with only concatenation, union, and complement correspond to star-free languages (Feb 8 problem). Provide a star-free regular expression for the following languages: (i) { w in Σ* | w contains at least one a }, (ii) (ab)* (all repitions of ab), and (iii) {w∈Σ* | between the first and last a (if they exist) there is no b}."
  - date: Feb 14
    text: "Consider a system of linear equations over finite languages, that is, a system of equations of the form X<sub>i</sub> = Σ<sub>j</sub> (c<sub>ij</sub> * X<sub>j</sub>) + d<sub>i</sub>, where each c<sub>ij</sub> and each d<sub>i</sub> is a finite language. Show that if this system has a solution then this solution is unique, and every component language of the solution is regular."
  - date: Feb 15
    text: "Prove that no weighted automata over real numbers with a singleton alphabet {a} can express the function f(a<sup>n</sup>) = λ<sup>n</sup> * e<sup>-λ</sup> / n! (the Poisson distribution with parameter λ)."
  - date: Feb 16
    text: "Similar to a push-down automaton with a stack, consider a *finite-state automaton with a queue*. Show that any langauge accepted by a push-down automaton with a stack is also accepted by a *finite-state automaton with a queue*."
  - date: Feb 17
    text: "Show that any language accepted by a *finite-state automaton with an array* is regular. Note that the array length is a fixed constant independent of the input length."
  - date: Feb 18
    text: "Show that L = { ww | w ∈ Σ* } can be accepted by a non-deterministic *finite-state automaton with a queue* (Feb 16 problem), but not a push-down automaton with a stack."
  - date: Feb 19
    text: "A context-free grammar is linear if each production contains at most one non-terminal. Show that the language of well-balanced parentheses cannot be generated by a linear grammar."
  - date: Feb 20
    text: "This problem extends the problem for Feb 14. Consider a system of polynomial equations over finite languages. Show that if this system has a solution then this solution is unique, and every component language of the solution is context-free language."
  - date: Feb 21
    text: "Prove that the set of context-free languages is closed under union, concatenation, and Kleene star."
  - date: Feb 22
    text: "Prove that the intersection of a regular language and a context-free language is context-free. The intersection of two context-free languages is not context-free. Using the result of Feb 21 problem, show that the set of context-free languages is not closed under complementation."
  - date: Feb 23
    text: "A deterministic Turing machine has a single infinite tape and a read/write head. Prove that a finite-state automaton with two stacks can simulate a deterministic Turing machine."
  - date: Feb 24
    text: "A k-counter machine is like a finite automaton equipped with k integer counters. Each counter can be incremented, decremented, and tested for zero. Show that a push-down automaton (with a stack) can simulate a 1-counter machine, but not vice-versa."
  - date: Feb 25
    text: "Show that a deterministic k-tape Turing machine (TM) that runs in time T(n) on inputs of length n can be simulated by a single-tape Turing machine in time O(T(n)<sup>2</sup>)."
  - date: Feb 26
    text: "A Random Access Machine consists of a finite state machine (control unit), a finite number of registers for temporary storage, and an unbounded sequence of memory cells that can store integers. Unlike a Turing machine, which accesses memory sequentially along a tape, a RAM can directly access any memory cell in a single step, hence the term \"random access.\" The machine operates by executing a sequence of instructions, which include arithmetic operations (such as addition, subtraction, and multiplication), data transfer between registers and memory cells, and conditional branching based on the contents of registers. Show that RAM is computationally equivalent to a deterministic Turing machine."
  - date: Feb 27
    text: "Consider the language {a<sup>n</sup>b<sup>n</sup>c<sup>n</sup>∣n≥1}. Show that this language can be simulated by a 2-counter machine but not a 1-counter machine (and hence not a push-down automaton)."
  - date: Feb 28
    text: "An unrestricted grammar is a grammar in which each production rule has the form α → β, where α is a non-empty string of terminals and/or non-terminals, and β is any string of terminals and/or non-terminals (possibly empty). Show that every the class of languages generated by unrestricted grammars is equivalent to the class of languages accepted by a nondeterministic Turing machine."
  - date: Mar 1
    text: ""
  - date: Mar 2
    text: ""
  - date: Mar 3
    text: ""
  - date: Mar 4
    text: ""
  - date: Mar 5
    text: ""
  - date: Mar 6
    text: ""
  - date: Mar 7
    text: ""
  - date: Mar 8
    text: ""
  - date: Mar 9
    text: ""
  - date: Mar 10
    text: ""
  - date: Mar 11
    text: ""
  - date: Mar 12
    text: ""
  - date: Mar 13
    text: ""
  - date: Mar 14
    text: ""
  - date: Mar 15
    text: ""
  - date: Mar 16
    text: ""
  - date: Mar 17
    text: ""
  - date: Mar 18
    text: ""
  - date: Mar 19
    text: ""
  - date: Mar 20
    text: ""
  - date: Mar 21
    text: ""
  - date: Mar 22
    text: ""
  - date: Mar 23
    text: ""
  - date: Mar 24
    text: ""
  - date: Mar 25
    text: ""
  - date: Mar 26
    text: ""
  - date: Mar 27
    text: ""
  - date: Mar 28
    text: ""
  - date: Mar 29
    text: ""
  - date: Mar 30
    text: ""
  - date: Mar 31
    text: ""
  - date: Apr 1
    text: ""
  - date: Apr 2
    text: ""
  - date: Apr 3
    text: ""
  - date: Apr 4
    text: ""
  - date: Apr 5
    text: ""
  - date: Apr 6
    text: ""
  - date: Apr 7
    text: ""
  - date: Apr 8
    text: ""
  - date: Apr 9
    text: ""
  - date: Apr 10
    text: ""
  - date: Apr 11
    text: ""
  - date: Apr 12
    text: ""
  - date: Apr 13
    text: ""
  - date: Apr 14
    text: ""
  - date: Apr 15
    text: ""
  - date: Apr 16
    text: ""
  - date: Apr 17
    text: ""
  - date: Apr 18
    text: ""
  - date: Apr 19
    text: ""
  - date: Apr 20
    text: ""
  - date: Apr 21
    text: ""
  - date: Apr 22
    text: ""
  - date: Apr 23
    text: ""
  - date: Apr 24
    text: ""
  - date: Apr 25
    text: ""
  - date: Apr 26
    text: ""
  - date: Apr 27
    text: ""
  - date: Apr 28
    text: ""
---

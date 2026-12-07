(** * Basics: Booleans and Basic Tactics *)

(** Student copy. Each exercise below is unfinished: replace
    [(* FILL IN HERE *)] and [Admitted.] by your own proof ending in
    [Qed.]. Worked examples and explanations are unchanged. *)

(** Rocq is at once a functional programming language and a language
    for stating and proving theorems about the programs written in it.
    This chapter introduces both halves, using enumerated types such as
    booleans and days of the week. We define functions by pattern
    matching, and prove short facts about them using a small set of
    tactics. The material follows the Basics chapter of Logical
    Foundations, Volume 1 of B. C. Pierce et al., Software
    Foundations. Like Software Foundations, this file uses only
    Rocq's built-in tactic language. *)

(** Read a few paragraphs, step through each example in the goal
    panel, then try the exercises before moving on. *)

(* ################################################################# *)
(** ** A data type by hand *)

(** Let us begin with a question: what is a type? For now, think of a
    type as a set of values. Every expression in Rocq has a type, and
    Rocq refuses to accept an expression whose type does not fit. The
    type of booleans, for example, has exactly two values. *)

(** A new type is introduced with [Inductive] by listing its
    _constructors_: the ways of building an element of the type.
    Rocq's prelude defines the booleans this way, with two
    constructors [true] and [false]. To see what the prelude does, we
    repeat the definition under a different name. *)

Inductive MyBool : Type :=
  | MyTrue
  | MyFalse.

(** There are exactly two values of [MyBool], and they are distinct:
    Rocq treats every pair of constructors as different, with no
    equations between them. A function with the domain [MyBool] is defined by
    saying what it returns for each constructor. Boolean negation is a
    first example. *)

Definition mynegb (b : MyBool) : MyBool :=
  match b with
  | MyTrue => MyFalse
  | MyFalse => MyTrue
  end.

(** The [match] expression picks a branch according to the shape of
    its input. Rocq checks that every constructor is covered; a
    missing case is an error. Two commands probe such a definition.
    [Compute] evaluates an expression, here printing [MyFalse], and
    [Check] prints the type of a term, here [MyBool -> MyBool]. *)

Compute mynegb MyTrue.

Check mynegb.

(** A function of two arguments has a type such as
    [MyBool -> MyBool -> MyBool], read as
    [MyBool -> (MyBool -> MyBool)]: a function from [MyBool] that
    returns another function from [MyBool] to [MyBool]. This is
    _currying_: supplying one argument at a time gives back a function
    waiting for the rest. *)

(** We now define the functions corresponding to AND and OR on
    booleans, and name them [myandb] and [myorb]. Each matches on its
    first argument and returns either the second argument or a
    constant. *)

Definition myandb (b c : MyBool) : MyBool :=
  match b with
  | MyTrue => c
  | MyFalse => MyFalse
  end.

(** Question: why does this definition of [myandb] compute AND?
    Hint: write out the result of [myandb b c] for each of the four
    pairs of values of [b] and [c], and compare with the truth table
    for AND. *)

Definition myorb (b c : MyBool) : MyBool :=
  match b with
  | MyTrue => MyTrue
  | MyFalse => c
  end.

(** Question: why does this definition of [myorb] compute OR? Try the
    same four-case check. *)


(** The next command prints [myandb MyTrue : MyBool -> MyBool]. This is
    an example of currying. The type of [myandb] is
    [MyBool -> MyBool -> MyBool], and [->] associates to the right, so
    this means [MyBool -> (MyBool -> MyBool)]: supplying one argument
    returns a function that is still waiting for the second. *)

Check myandb MyTrue.


(** Exercise: use [Check] to find the types of [myandb MyFalse] and
    [myandb MyTrue MyFalse]. Do they match what you expected? *)

(** Once functions are defined, we can state claims about them. Just as
    a function is introduced with the keyword [Definition], a claim is
    introduced with the keyword [Theorem] or [Example]. The two are
    interchangeable; by convention, a claim about one specific
    computation is written as an [Example]. Either way the claim has a
    name, and it is proved in exactly the same way.

    A proof begins with [Proof.] and is built from _tactics_: commands
    that transform the current goal, which Rocq displays in the goal
    panel. When no goals remain, [Qed.] ends the proof and Rocq records
    the theorem. *)

(** Observe and Infer:

    Below is our first proof. Step through it one line at a time and
    watch how the goal panel changes after each line.

    - What does [unfold mynegb.] do to the goal?
    - What does [reflexivity.] do, and why does the goal disappear
      afterwards instead of changing? *)

Example test_mynegb : mynegb (mynegb MyTrue) = MyTrue.
Proof.
  unfold mynegb.
  reflexivity.
Qed.

(** The tactic [unfold mynegb] replaces [mynegb] by its definition,
    exposing the [match] that was hidden behind the name. The tactic
    [reflexivity] closes a goal of the form [x = y] when both sides
    evaluate to the same value. Here Rocq evaluates both sides to
    [MyTrue], sees that they are equal, and the proof is complete.

    (In fact [unfold] was not needed here: [reflexivity] unfolds
    definitions by itself, as the next exercise will show. We used
    [unfold] so that you could watch it happen.) *)

(** *** Reading the goal panel *)

(** While a proof is open, Rocq's goal panel shows a line of [=]
    signs. Below the line is the _goal_, what remains to be proved.
    Above it are the _hypotheses_ (also called the _context_): the
    variables and assumptions you may use. In [test_mynegb] the context
    is empty, so the panel shows only the goal, which [unfold] and
    [reflexivity] transform and then close. When a proof splits into
    several cases, each case is a separate _subgoal_, and the panel
    lists them all; you work on the first one.

    Two kinds of input appear in this file. _Commands_ such as
    [Definition], [Compute], [Check], [Print], [Example] and [Proof]
    act on the file as a whole. _Tactics_ such as [unfold] and
    [reflexivity] act only inside a proof, between [Proof.] and
    [Qed.], and each one changes the current goal. *)

(** *** When a proof goes wrong *)

(** Not every attempt succeeds, and the error messages are part of
    learning. The command [Fail] tells Rocq that the next command is
    _expected_ to fail, and Rocq then carries on. Here is a false
    claim: [mynegb MyTrue] is [MyFalse], not [MyTrue]. *)

Example wrong : mynegb MyTrue = MyTrue.
Proof.
  Fail reflexivity.
  (* Rocq reports:
       Unable to unify "MyTrue" with "mynegb MyTrue".
     The two sides do not evaluate to the same value. *)
  Fail Qed.
  (* Rocq reports: Attempt to save an incomplete proof. A goal
     remains open, so [Qed] is refused. *)
Abort.

(** [Abort.] throws the unfinished proof away. Here is a second false
    claim, [andb true false] is [false], to practise on: *)

Example wrong2 : andb true false = true.
Proof.
  Fail reflexivity.
Abort.

(** Its cousin [Admitted.] instead accepts the statement _without_ a
    proof, and Rocq marks it as unproved. Use [Admitted.] for a claim
    you are not ready to prove yet; replace it by a real proof and
    [Qed.] when you are. *)

Example later1 : negb (negb true) = true.
Proof.
Admitted.

Example later2 : orb false false = false.
Proof.
Admitted.

(** Both [later1] and [later2] are true and easy to prove, but Rocq
    now treats them as assumed. Avoid leaving [Admitted.] in a finished
    file.

    When [Qed.] succeeds, Rocq re-checks the whole proof, not just the
    last step. A finished proof is a term, and [Print] shows it: *)

Print test_mynegb.

(** The result is [eq_refl], the proof term for [x = x]. The tactic
    [reflexivity] did nothing more than build it. *)

(** **** Exercise: 1 star, standard (next_working_day)

    An enumerated type need not have only two constructors. Here is a
    type of days. *)

Inductive day : Type :=
  | monday | tuesday | wednesday | thursday | friday
  | saturday | sunday.

(** Define a function [next_working_day : day -> day] that returns the
    next working day, treating Saturday and Sunday as rolling over to
    Monday. Several constructors may share a branch of a [match], as in
    [| friday | saturday | sunday => monday]. Then prove the example
    using only [reflexivity], with no [unfold]. *)

Definition next_working_day (d : day) : day.
Admitted.

Example test_next_working_day :
  next_working_day (next_working_day saturday) = tuesday.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** **** Exercise: 1 star, standard (mynand)

    Define [mynand] _without_ using [match], by composing [myandb] and
    [mynegb]. Then prove the example below, which has a variable [b]
    whose value is unknown. *)

Definition mynand (b c : MyBool) : MyBool.
Admitted.

(** Notice that [b] is arbitrary in the next example. We do not need
    to know its value, because [myandb] looks only at its first
    argument: when that is [MyFalse], the result is [MyFalse] whatever
    [b] is. When a function does need to look at [b], we will need case
    analysis (see [destruct], later). Prove the example by spelling
    out an [unfold] for each of [mynand], [myandb] and [mynegb], then
    [reflexivity]. Step through to watch each one. *)

Example test_mynand_false_l (b : MyBool) :
  mynand MyFalse b = MyTrue.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** **** Exercise: 1 star, standard (myxor)

    Define [myxor], the exclusive or, by any means you like. Use
    [Compute] to check that [myxor MyTrue MyFalse] is [MyTrue] and
    that [myxor MyTrue MyTrue] is [MyFalse]. Then prove the example
    below using only [reflexivity]. *)

Definition myxor (b c : MyBool) : MyBool.
Admitted.

Compute myxor MyTrue MyFalse.

Compute myxor MyTrue MyTrue.

Example test_myxor : myxor MyTrue MyTrue = MyFalse.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** From here on we use the prelude's [bool], with constructors [true]
    and [false] and operations [negb], [andb] and [orb]. These behave
    like [mynegb], [myandb] and [myorb]. *)

(* ################################################################# *)
(** ** Propositions and proofs *)

(** A statement in Rocq is a term of type [Prop]. The equation
    [negb true = false] is a proposition, and so are
    [forall b : bool, negb (negb b) = b] and [negb true = true]. A
    proposition is a claim to be proved; a [bool] is a value to be
    computed. The two live on different levels: [bool] belongs to the
    functional language, [Prop] to the specification language. A
    boolean [b] gives the proposition [b = true], but a proposition
    need not come from any boolean. The distinction returns in the section on logical
    equivalence.

    Proving a proposition is done in interaction with Rocq. We state
    the claim, open a proof script with [Proof.], issue _tactics_ that
    transform the current goal, and close the script with [Qed.] once
    every goal is closed. *)

(** *** Proof by computation *)

(** Some theorems hold by evaluation alone. [andb true b] computes to
    [b] for every [b], since [andb] matches on its first argument. *)

Theorem andb_true_l (b : bool) : andb true b = b.
Proof.
  simpl.
  reflexivity.
Qed.

(** The tactic [simpl] evaluates the goal as far as it can: here
    [andb true b] reduces to [b], leaving [b = b]. Then [reflexivity]
    closes the goal, because both sides are the same. (In fact
    [reflexivity] computes by itself, so [simpl] is optional here;
    we include it to show the step. It becomes essential when a goal
    needs to be simplified but is not yet an equation between equal
    terms.) *)

(** The command [Print] shows that a theorem with an argument is a function:

    [Print andb_true_l.] prints [fun b : bool => eq_refl], so the proof
    takes any boolean [b] and returns a proof that [andb true b = b]. *)

Print andb_true_l.

(** **** Exercise: 1 star, standard (orb_false_l)

    Prove that [orb false b = b] in the same way. *)

Theorem orb_false_l (b : bool) : orb false b = b.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** *** Proof by rewriting *)

(** Other theorems rest on a hypothesis. *)

Theorem negb_symm (b c : bool) : b = c -> negb b = negb c.
Proof.
  intros H.
  rewrite H.
  reflexivity.
Qed.

(** In the statement, [(b c : bool)] are _arguments_ of the theorem:
    they are already in the context when the proof begins, so we do
    not [intros] them. Only the premise [b = c], which is part of the
    goal itself, needs to be introduced. The goal starts as
    [b = c -> negb b = negb c]. Each tactic changes the goal:
    - [intros H] moves the premise into the context under the name
      [H], so the goal becomes [negb b = negb c] with [H : b = c] to
      hand.
    - [rewrite H] finds every [b] in the goal and replaces it by [c].
      The goal becomes [negb c = negb c].
    - [reflexivity] closes this equation, whose two sides are the
      same.

    To rewrite in the other direction, write [rewrite <- H]: the arrow
    reads the equation right to left. *)

(** **** Exercise: 1 star, standard (andb_rewrite) *)

Theorem andb_rewrite (b c d : bool) :
  b = c -> c = d -> andb b c = andb c d.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** *** Proof by case analysis *)

(** The theorem [negb (negb b) = b] does not compute in one go,
    because [negb] cannot match on a variable. Splitting on the values
    of [b] gives two goals that do. *)

Theorem negb_involutive (b : bool) : negb (negb b) = b.
Proof.
  destruct b.
  - reflexivity.
  - reflexivity.
Qed.

(** [destruct b] produces one goal for [b = true] and one for
    [b = false]. Each is handled under its own bullet [-], and
    [reflexivity] closes it by computation. Rocq's goal panel shows
    the remaining goals at each step; the bullets tell Rocq which goal
    you are working on. *)

(** **** Exercise: 1 star, standard (orb_true_r)

    Prove [orb b true = true] by case analysis on [b]. *)

Theorem orb_true_r (b : bool) : orb b true = true.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** Case analysis can be repeated on a second variable. Each
    [destruct] splits the first open goal, and [reflexivity] then
    closes the goals one at a time. *)

Theorem andb_comm (b c : bool) : andb b c = andb c b.
Proof.
  destruct b.
  destruct c.
  reflexivity.
  reflexivity.
  destruct c.
  reflexivity.
  reflexivity.
Qed.

(** Splitting [b] gives two goals, and splitting [c] in each gives four
    in all. Writing every step by hand is tedious, so Rocq lets us
    chain tactics with a semicolon: in [t1; t2], the tactic [t2] runs
    on _every_ goal that [t1] produces. The same proof becomes
    [destruct b; destruct c; reflexivity]. *)

(** **** Exercise: 1 star, standard (orb_comm)

    Prove this using a semicolon chain. *)

Theorem orb_comm (b c : bool) : orb b c = orb c b.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** **** Exercise: 1 star, standard (de_morgan_andb)

    Prove one of De Morgan's laws for booleans, again using a
    semicolon chain. *)

Theorem de_morgan_andb (b c : bool) :
  negb (andb b c) = orb (negb b) (negb c).
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** A case split can also expose a hypothesis that is false. Two more
    tactics close goals:
    - [exact H] closes the goal when [H] is a hypothesis (or lemma)
      whose statement is exactly the goal.
    - [discriminate H] closes any goal when [H] equates two different
      constructors, such as [false = true]. Since constructors are
      distinct (as we saw for [MyBool]), such a hypothesis can never
      be true, so anything follows from it. *)

Theorem andb_true_elim (b c : bool) :
  andb b c = true -> c = true.
Proof.
  destruct b; simpl.
  - intros H. exact H.
  - intros H. discriminate H.
Qed.

(** [destruct b; simpl] splits and simplifies both goals. In the first
    ([b = true]), [andb true c] becomes [c], so the goal is
    [c = true -> c = true]; after [intros H] the hypothesis
    [H : c = true] is exactly the goal, and [exact H] closes it. In
    the second ([b = false]), [andb false c] becomes [false], and the
    hypothesis is [false = true], an equation between distinct
    constructors. No such equation can hold, and [discriminate H]
    closes the goal. *)

(** **** Exercise: 1 star, standard (orb_false_elim)

    Prove [orb b c = false -> c = false] in the same way. *)

Theorem orb_false_elim (b c : bool) :
  orb b c = false -> c = false.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** **** Exercise: 2 stars, standard (andb_eq_orb)

    Hint: the tactic [simpl in H] simplifies the hypothesis [H]
    instead of the goal. *)

Theorem andb_eq_orb (b c : bool) : andb b c = orb b c -> b = c.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** **** Exercise: 2 stars, standard (orb_eq_andb)

    The same technique proves the mirror image. *)

Theorem orb_eq_andb (b c : bool) : orb b c = andb b c -> b = c.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** A reference card for the tactics in this file, in the order they
    were introduced:
    - [reflexivity]: close [x = y] when both sides compute to the same
      value.
    - [unfold f]: replace [f] by its definition.
    - [simpl] (or [simpl in H]): simplify the goal (or hypothesis [H])
      by computation.
    - [intros x H]: move a premise into the context, naming it.
    - [rewrite L] / [rewrite <- L]: rewrite with an equation [L], left
      to right or right to left.
    - [destruct x]: split on the constructors of [x]; [t1; t2] runs
      [t2] on every goal [t1] produces.
    - [exact H]: close the goal with a hypothesis [H].
    - [discriminate H]: close a goal from an equation between distinct
      constructors.
    - [Admitted.]: accept an unproved statement; [Abort.]: discard a
      proof.

    Coming in later chapters: [apply], [assumption], [revert],
    [destruct x eqn:E], [induction], [inversion]. *)

(** The next chapter, [formulas.v], applies these tactics to a larger
    example: propositional logic. *)

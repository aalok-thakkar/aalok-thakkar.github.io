(** * Basics: Booleans, Formulae and Equivalence *)

(** Rocq is at once a functional programming language and a language
    for stating and proving theorems about the programs written in it.
    Our running example is propositional logic: we define a type of
    formulae, a function that evaluates a formula under a valuation,
    and a notion of logical equivalence, and we prove a handful of
    short facts about them. The sections on booleans and tactics
    follow the Basics chapter of Logical Foundations, Volume 1 of
    B. C. Pierce et al., Software Foundations. Software Foundations
    uses Rocq's built-in tactic language; we use SSReflect throughout,
    loaded by the following line. *)

From Corelib Require Import ssreflect.

(** Each exercise is marked with one to four stars by difficulty: one
    star for a few minutes of work, four for a longer project. Each
    exercise ends with the marker [(** [] *)]. Do not rename or delete
    any exercise, so that the file still compiles and your solutions
    can be checked.
    If you cannot finish a proof, end it with [Admitted] rather than
    [Abort]: [Abort] discards the theorem, and later lines that use it
    then fail. *)

(** Read a few paragraphs, step through each example in the goal
    panel, then try the exercises before moving on. *)

(* ################################################################# *)
(** * A Data Type by Hand *)

(** A new type is introduced with [Inductive] by listing its
    _constructors_: the ways of building an element of the type.
    Rocq's prelude defines the booleans this way, with two
    constructors [true] and [false]. To see what the prelude does,
    let's repeat the definition under a different name. *)

Inductive MyBool : Type :=
  | MyTrue
  | MyFalse.

(** There are exactly two values of [MyBool], and they are distinct:
    Rocq treats every pair of constructors as different, with no
    equations between them. A function on [MyBool] is defined by
    saying what it returns for each constructor. We start with boolean
    negation. *)

Definition mynegb (b : MyBool) : MyBool :=
  match b with
  | MyTrue => MyFalse
  | MyFalse => MyTrue
  end.

(** The [match] expression picks a branch according to the shape of
    its input. Rocq checks that every constructor is covered; a
    missing case is an error. Two commands probe such a definition.
    [Compute] evaluates an expression, and [Check] prints the type of
    a term. We show Rocq's response in a comment after each command. *)

Compute mynegb MyTrue.
(* ==> MyFalse : MyBool *)
Check mynegb.
(* ==> mynegb : MyBool -> MyBool *)

(** A function of two arguments has a type such as
    [MyBool -> MyBool -> MyBool], read as
    [MyBool -> (MyBool -> MyBool)]: a function from [MyBool] that
    returns another function from [MyBool] to [MyBool]. This is
    _currying_: supplying one argument at a time gives back a function
    waiting for the rest. Conjunction and disjunction are defined by
    matching on the first argument and returning either the second
    argument or a constant. *)

Definition myandb (b c : MyBool) : MyBool :=
  match b with
  | MyTrue => c
  | MyFalse => MyFalse
  end.

Definition myorb (b c : MyBool) : MyBool :=
  match b with
  | MyTrue => MyTrue
  | MyFalse => c
  end.

(** Supplying one argument to [myandb] gives a function of one
    argument. *)

Check myandb MyTrue.
(* ==> myandb MyTrue : MyBool -> MyBool *)

(** A claim about a particular computation is stated as an [Example]
    and proved. *)

Example test_mynegb : mynegb (mynegb MyTrue) = MyTrue.
Proof. by []. Qed.

(** The [by []] tactic closes a goal that it can finish without
    further help: an equation whose two sides compute to the same
    value, a goal that is one of the hypotheses, or a goal with a
    hypothesis equating two distinct constructors. Here Rocq evaluates
    both sides to [MyTrue] and sees that they are equal. *)

(** **** Exercise: 1 star, standard (next_working_day)

    An enumerated type need not have only two constructors. Here is a
    type of days. *)

Inductive day : Type :=
  | monday | tuesday | wednesday | thursday | friday
  | saturday | sunday.

(** Fill in the definition of [next_working_day : day -> day], which
    returns the next working day, treating Saturday and Sunday as
    rolling over to Monday. Then prove the example. Hint: several
    constructors may share a branch of a [match], as in
    [| friday | saturday | sunday => monday]. *)

Definition next_working_day (d : day) : day
  (* REPLACE THIS LINE WITH ":= _your_definition_ ." *). Admitted.

Example test_next_working_day :
  next_working_day (next_working_day saturday) = tuesday.
(* FILL IN HERE *) Admitted.
(** [] *)

(** **** Exercise: 1 star, standard (mynand)

    Fill in the definition of [mynand] _without_ using [match], by
    composing [myandb] and [mynegb]. Then prove the three examples. *)

Definition mynand (b c : MyBool) : MyBool
  (* REPLACE THIS LINE WITH ":= _your_definition_ ." *). Admitted.

Example test_mynand1 : mynand MyTrue MyTrue = MyFalse.
(* FILL IN HERE *) Admitted.

Example test_mynand2 : mynand MyFalse MyTrue = MyTrue.
(* FILL IN HERE *) Admitted.

Example test_mynand3 : mynand MyTrue MyFalse = MyTrue.
(* FILL IN HERE *) Admitted.
(** [] *)

(** **** Exercise: 1 star, standard (myxor)

    Fill in the definition of [myxor], the exclusive or, by any means
    you like, and prove the two examples. *)

Definition myxor (b c : MyBool) : MyBool
  (* REPLACE THIS LINE WITH ":= _your_definition_ ." *). Admitted.

Example test_myxor1 : myxor MyTrue MyFalse = MyTrue.
(* FILL IN HERE *) Admitted.

Example test_myxor2 : myxor MyTrue MyTrue = MyFalse.
(* FILL IN HERE *) Admitted.
(** [] *)

(** From here on we use the prelude's [bool], with constructors [true]
    and [false] and operations [negb], [andb] and [orb]. These behave
    like [mynegb], [myandb] and [myorb]. *)

(* ################################################################# *)
(** * Propositions and Proofs *)

(** A statement in Rocq is a term of type [Prop]. The equation
    [negb true = false] is a proposition, and so are
    [forall b : bool, negb (negb b) = b] and [negb true = true]. A
    proposition is a claim to be proved; a [bool] is a value to be
    computed, so [bool] belongs to the programming language and [Prop]
    to the language of theorems. A
    boolean [b] gives the proposition [b = true], but a proposition
    need not come from any boolean. The distinction returns in the
    section on logical equivalence.

    We prove a proposition in interaction with Rocq. We state the
    claim, open a proof script with [Proof.], issue _tactics_ that
    transform the current goal, and close the script with [Qed.] once
    every goal is closed. *)

(* ================================================================= *)
(** ** Proof by Computation *)

(** Some theorems hold by evaluation alone. [andb true b] computes to
    [b] for every [b], since [andb] matches on its first argument. *)

Theorem andb_true_l (b : bool) : andb true b = b.
Proof. by []. Qed.

(** Here [by []] evaluates both sides and closes the goal because
    they coincide. By the same reasoning, [orb false b = b],
    [negb false = true] and [negb true = false] each hold with
    [by []]. *)

(* ================================================================= *)
(** ** Proof by Rewriting *)

(** Other theorems rest on a hypothesis, which we use with the
    [rewrite] tactic. *)

Theorem negb_symm (b c : bool) : b = c -> negb b = negb c.
Proof.
  move=> H.
  rewrite H.
  by [].
Qed.

(** The goal starts as [b = c -> negb b = negb c]. Each tactic
    changes the goal:
    - [move=> H] moves the premise into the context under the name
      [H], so the goal becomes [negb b = negb c] with [H : b = c] to
      hand.
    - [rewrite H] finds every [b] in the goal and replaces
      it by [c]. The goal becomes [negb c = negb c].
    - [by []] closes this equation, whose two sides are the same.

    To rewrite in the other direction, write [rewrite -H]: the minus
    sign reads the equation right to left. *)

(** **** Exercise: 1 star, standard (andb_rewrite) *)

Theorem andb_rewrite (b c d : bool) :
  b = c -> c = d -> andb b c = andb c d.
Proof.
  (* FILL IN HERE *) Admitted.
(** [] *)

(* ================================================================= *)
(** ** Proof by Case Analysis *)

(** The theorem [negb (negb b) = b] does not compute in one go,
    because [negb] cannot match on a variable. Splitting on the values
    of [b] gives two goals that do. The [case:] tactic performs this
    split. *)

Theorem negb_involutive (b : bool) : negb (negb b) = b.
Proof.
  case: b.
  - by [].
  - by [].
Qed.

(** Here [case: b] produces one goal for [b = true] and one for
    [b = false]. We handle each under its own bullet [-], and [by []]
    closes it by computation. Rocq's goal panel shows the remaining
    goals at each step; the bullets tell Rocq which goal you are
    working on.

    Two case splits chain with a semicolon. *)

Theorem andb_comm (b c : bool) : andb b c = andb c b.
Proof.
  (* FILL IN HERE *) Admitted.

(** The first split, [case: b], produces two goals. The semicolon
    applies [case: c] to each of them, leaving four, and [by] requires
    that [by []] closes each one. The semicolon comes from Ltac, Rocq's
    built-in tactic language, and SSReflect proofs use it often.

    A case split can expose a hypothesis that is false. The switch
    [/=] after a tactic simplifies every goal by computation. *)

Theorem andb_true_elim (b c : bool) :
  andb b c = true -> c = true.
Proof.
  (* FILL IN HERE *) Admitted.

(** The tactic [case: b => /=] splits and simplifies both goals. In
    the first goal ([b = true]), [andb true c] becomes [c] and the
    hypothesis [H : c = true] is the goal; [exact: H] closes it. In
    the second ([b = false]), the hypothesis is [false = true], an
    equation between distinct constructors. No such equation can
    hold, and [discriminate H] closes the goal. ([by []] would also
    close both goals, but the long form says what is happening.) *)

(** **** Exercise: 1 star, standard (orb_comm)

    Prove the following theorem by case analysis on both
    arguments. *)

Theorem orb_comm (b c : bool) : orb b c = orb c b.
Proof.
  (* FILL IN HERE *) Admitted.
(** [] *)

(** **** Exercise: 2 stars, standard (andb_eq_orb) *)

Theorem andb_eq_orb (b c : bool) : andb b c = orb b c -> b = c.
Proof.
  (* FILL IN HERE *) Admitted.
(** [] *)

(** **** Exercise: 1 star, standard (de_morgan_bool)

    Prove the De Morgan laws for booleans. *)

Theorem de_morgan_andb (b c : bool) :
  negb (andb b c) = orb (negb b) (negb c).
Proof.
  (* FILL IN HERE *) Admitted.

Theorem de_morgan_orb (b c : bool) :
  negb (orb b c) = andb (negb b) (negb c).
Proof.
  (* FILL IN HERE *) Admitted.
(** [] *)

(** **** Exercise: 2 stars, standard (negb_inj)

    Prove that [negb] is injective. Hint: case analysis on [b], then
    on [c], then [discriminate] the impossible cases. *)

Theorem negb_inj (b c : bool) : negb b = negb c -> b = c.
Proof.
  (* FILL IN HERE *) Admitted.
(** [] *)

(** For reference, here are the tactics we use in this file and in
    the later ones:
    - [move=> x H] introduces a variable or premise, naming it.
    - [move: H] puts a hypothesis back into the goal as a premise.
    - [apply: L] reduces the goal to the premises of [L].
    - [exact: L] closes the goal with [L].
    - [rewrite L] rewrites left to right with an equation [L];
      [rewrite -L] rewrites right to left.
    - [case: x] splits on the constructors of [x].
    - [elim: x] does structural induction on [x] (see [Induction]).
    - [/=] simplifies by computation; [//] closes the goals that
      [by []] closes.
    - [by []] closes a goal by computation, by a hypothesis, or from an
      equation between distinct constructors.
    - [discriminate H] closes a goal from an equation [H] between
      distinct constructors.
    - [inversion H] derives what must hold for a derivation [H] to
      exist (see [Induction]). *)

(* ################################################################# *)
(** * Propositional Formulae *)

(** On paper, a propositional formula is built by the grammar
[[
    phi, psi ::= p_i | ~ phi | phi /\ psi | phi \/ psi
]]
    We encode this as an inductive type. Atoms are indexed by natural
    numbers, and each connective becomes a constructor. *)

Inductive form : Type :=
  | Atom (x : nat)
  | Not (p : form)
  | And (p q : form)
  | Or (p q : form).

(** Unlike [MyBool], this type is _recursive_: the constructors [Not],
    [And] and [Or] take formulae as arguments. Elements of [form] are
    therefore trees, with atoms at the leaves and connectives at the
    internal nodes. The formula [p_0 \/ ~ p_1] is the term
    [Or (Atom 0) (Not (Atom 1))], a tree with one [Or] node whose
    children are [Atom 0] and a [Not] subtree holding [Atom 1].

    A term of [form] is a syntactic object: a tree of symbols. It does
    not yet have a truth value, because we have said nothing about
    what its atoms mean. To talk about truth, we interpret the atoms,
    and that interpretation is a _valuation_: a function from atoms to
    booleans. In Rocq this is a function from [nat] to [bool]. *)

Definition valuation := nat -> bool.

(** Let [p_0] stand for "it is raining" and [p_1] for "the ground is
    wet". A particular day's weather is a valuation [v]; for a rainy day with
    a wet ground, [v p_0 = true] and [v p_1 = true]. The formula
    [Or (Not (Atom 0)) (Atom 1)] encodes [~ p_0 \/ p_1], that is "it is
    not raining, or the ground is wet"; with [v] as above, we expect
    the formula to evaluate to [true].

    The truth value of a formula under a valuation is computed by
    recursion on the formula's structure: at an atom, we look up its
    value; at a connective, we apply the corresponding boolean
    operation to the values of the subformulae. A recursive function
    is introduced with [Fixpoint]. *)

Fixpoint eval (v : valuation) (p : form) : bool :=
  match p with
  | Atom x => v x
  | Not p => negb (eval v p)
  | And p q => andb (eval v p) (eval v q)
  | Or p q => orb (eval v p) (eval v q)
  end.

(** Each recursive call is on a subformula. Rocq requires every
    recursive call in a [Fixpoint] to be on a structural subterm of
    the argument, which guarantees termination. Without this
    restriction, Rocq would accept
    [Fixpoint loop (n : nat) : False := loop n], and [loop 0] would
    be a proof of [False], making the logic unsound.

    To try the definition, let's set up two valuations. [v_rainy]
    returns [true] for [p_0] (raining) and for [p_1] (wet), and
    [false] for every other atom. [v_dry] returns [false] for [p_0]
    and [true] for [p_1] (a wet ground on a dry day, perhaps after a
    wash). *)

Definition v_rainy : valuation :=
  fun x => orb (Nat.eqb x 0) (Nat.eqb x 1).
Definition v_dry : valuation :=
  fun x => Nat.eqb x 1.

Compute eval v_rainy (Or (Not (Atom 0)) (Atom 1)).
(* ==> true : bool *)
Compute eval v_dry   (Or (Not (Atom 0)) (Atom 1)).
(* ==> true : bool *)

(** The first formula is true because [p_1] holds; the second is true
    because [~ p_0] holds. A valuation making neither disjunct
    true would refute the formula. *)

(** **** Exercise: 1 star, standard (eval_example)

    Fill in the definition of [ex_form], the formula
    [(p_0 /\ p_1) \/ ~ p_2] as a term of type [form]. Then compute its
    value under [v_rainy] and under a valuation of your choice that
    refutes it. *)

Definition ex_form : form
  (* REPLACE THIS LINE WITH ":= _your_definition_ ." *). Admitted.

(* FILL IN HERE *)
(** [] *)

(** **** Exercise: 1 star, standard (Imp)

    Fill in the definition of [Imp p q], the implication "[p] implies
    [q]", using [Not] and [Or]. Then compute the value of
    [Imp (Atom 0) (Atom 1)] under a valuation where [p_0] holds and
    [p_1] does not. *)

Definition Imp (p q : form) : form
  (* REPLACE THIS LINE WITH ":= _your_definition_ ." *). Admitted.

(* FILL IN HERE *)
(** [] *)

(** **** Exercise: 2 stars, standard (size)

    Fill in the definition of [size], which counts the constructors in
    a formula. Then compute the size of the formula
    [~ (p_0 /\ (p_1 \/ ~ p_2))]. *)

Fixpoint size (p : form) : nat
  (* REPLACE THIS LINE WITH ":= _your_definition_ ." *). Admitted.

(* FILL IN HERE *)
(** [] *)

(* ################################################################# *)
(** * Logical Equivalence *)

(** Two formulae are _logically equivalent_ when they agree under
    every valuation, that is, under every function of type
    [nat -> bool]. A proposition states this directly, so we use one.
    (A boolean test also exists, since only the finitely many atoms of
    the two formulae matter, but writing it means building truth
    tables.) *)

Definition equiv (p q : form) : Prop :=
  forall v : valuation, eval v p = eval v q.

(** To prove that two formulae are equivalent, we take an arbitrary
    valuation [v] and show that the two sides evaluate to the same
    boolean under [v]. *)

(* ================================================================= *)
(** ** Double Negation *)

(** We start with the equivalence of [~ ~ p] and [p]. *)

Theorem double_negation (p : form) :
  equiv (Not (Not p)) p.
Proof.
  move=> v /=.
  by case: (eval v p).
Qed.

(** The tactic [move=> v] introduces the valuation and unfolds [equiv],
    and [/=] computes what it can: the goal becomes
    [negb (negb (eval v p)) = eval v p]. We cannot compute [eval v p]
    any further, since [p] and [v] are unknown, but it is a boolean,
    so [case: (eval v p)] splits on its two possible values. Each
    case holds by computation, and [by] closes both. *)

(* ================================================================= *)
(** ** De Morgan *)

(** The first De Morgan law needs a split on two such values. *)

Theorem de_morgan_and (p q : form) :
  equiv (Not (And p q)) (Or (Not p) (Not q)).
Proof.
  (* FILL IN HERE *) Admitted.

(** Four cases remain after the two splits, one for each pair of truth
    values; [by] closes each of them by computation. *)

(** **** Exercise: 1 star, standard (de_morgan_or)

    Prove the second De Morgan law: [~ (p \/ q)] is equivalent to
    [~ p /\ ~ q]. *)

Theorem de_morgan_or (p q : form) :
  equiv (Not (Or p q)) (And (Not p) (Not q)).
Proof.
  (* FILL IN HERE *) Admitted.
(** [] *)

(** **** Exercise: 1 star, standard (idempotence)

    Prove idempotence: [p /\ p] is equivalent to [p], and [p \/ p] is
    equivalent to [p]. *)

Theorem and_idem (p : form) : equiv (And p p) p.
Proof.
  (* FILL IN HERE *) Admitted.

Theorem or_idem (p : form) : equiv (Or p p) p.
Proof.
  (* FILL IN HERE *) Admitted.
(** [] *)

(** **** Exercise: 1 star, standard (absorption)

    Prove absorption: [p /\ (p \/ q)] is equivalent to [p], and
    [p \/ (p /\ q)] is equivalent to [p]. *)

Theorem and_absorb (p q : form) : equiv (And p (Or p q)) p.
Proof.
  (* FILL IN HERE *) Admitted.

Theorem or_absorb (p q : form) : equiv (Or p (And p q)) p.
Proof.
  (* FILL IN HERE *) Admitted.
(** [] *)

(** **** Exercise: 2 stars, standard (distributivity)

    Prove distributivity: [p /\ (q \/ r)] is equivalent to
    [(p /\ q) \/ (p /\ r)]. *)

Theorem and_or_distr (p q r : form) :
  equiv (And p (Or q r)) (Or (And p q) (And p r)).
Proof.
  (* FILL IN HERE *) Admitted.
(** [] *)

(* ================================================================= *)
(** ** Properties of [equiv] *)

(** The relation [equiv] is reflexive, symmetric and transitive. We
    prove transitivity by using the two hypotheses as rewriting
    rules. *)

Theorem equiv_trans (p q r : form) :
  equiv p q -> equiv q r -> equiv p r.
Proof.
  (* FILL IN HERE *) Admitted.

(** The hypothesis [Hpq] has type [forall v, eval v p = eval v q].
    The tactic [rewrite Hpq] finds an instance of the left side in the
    goal [eval v p = eval v r] and rewrites it; the goal becomes
    [eval v q = eval v r], which is [Hqr] applied to [v]. *)

(** **** Exercise: 1 star, standard (equiv_refl_sym)

    Prove that [equiv] is reflexive and symmetric. *)

Theorem equiv_refl (p : form) : equiv p p.
Proof.
  (* FILL IN HERE *) Admitted.

Theorem equiv_sym (p q : form) : equiv p q -> equiv q p.
Proof.
  (* FILL IN HERE *) Admitted.
(** [] *)

(** **** Exercise: 2 stars, standard (equiv_congruence)

    Prove that [equiv] is a congruence for each connective: if
    [equiv p p'] and [equiv q q'], then [equiv (Not p) (Not p')],
    [equiv (And p q) (And p' q')] and [equiv (Or p q) (Or p' q')]. *)

Theorem equiv_not (p p' : form) : equiv p p' -> equiv (Not p) (Not p').
Proof.
  (* FILL IN HERE *) Admitted.

Theorem equiv_and (p p' q q' : form) :
  equiv p p' -> equiv q q' -> equiv (And p q) (And p' q').
Proof.
  (* FILL IN HERE *) Admitted.

Theorem equiv_or (p p' q q' : form) :
  equiv p p' -> equiv q q' -> equiv (Or p q) (Or p' q').
Proof.
  (* FILL IN HERE *) Admitted.
(** [] *)

(* ################################################################# *)
(** * Negation Normal Form *)

(** A formula is in _negation normal form_ when every [Not] is applied
    directly to an atom. For example, [~ p_0 \/ (p_1 /\ ~ p_2)] is in
    negation normal form, but [~ (p_0 /\ p_1)] is not: its [Not] sits
    on a conjunction. *)

(* ================================================================= *)
(** ** Checking the Property *)

(** Being in negation normal form is a decidable property, which we
    check with a boolean function. Patterns in a [match] may be nested
    and are tried in order; two branches with the same right-hand side
    may be joined with [|]. *)

Fixpoint is_nnf (p : form) : bool :=
  match p with
  | Atom _ => true
  | Not (Atom _) => true
  | Not _ => false
  | And p q | Or p q => andb (is_nnf p) (is_nnf q)
  end.

(** The third branch [Not _ => false] applies to a negation whose
    argument is not an atom, because the second branch has already
    caught the case where it is. The underscore matches any term
    without naming it. *)

(* ================================================================= *)
(** ** Producing a Formula in Normal Form *)

(** A function [nnf] should translate every formula to an equivalent
    one in negation normal form. Its direct definition would apply the
    De Morgan laws: the translation of [Not (And p q)] is the
    disjunction of the translations of [Not p] and [Not q]. Rocq
    rejects this, since the recursive call is on [Not p], which is not
    a subterm of [Not (And p q)]. Instead, we translate a formula
    together with a _polarity_ [b], a boolean that records
    whether the formula appears under an even ([true]) or odd
    ([false]) number of negations. A negation flips the polarity and
    disappears. *)

Fixpoint nnf_pol (b : bool) (p : form) : form :=
  match p with
  | Atom x => if b then Atom x else Not (Atom x)
  | Not p => nnf_pol (negb b) p
  | And p q => if b then And (nnf_pol b p) (nnf_pol b q)
               else Or (nnf_pol b p) (nnf_pol b q)
  | Or p q => if b then Or (nnf_pol b p) (nnf_pol b q)
              else And (nnf_pol b p) (nnf_pol b q)
  end.

Definition nnf (p : form) : form := nnf_pol true p.

(** Every recursive call is on an immediate subterm. Under positive
    polarity the structure is kept; under negative polarity, atoms are
    negated and [And] and [Or] swap, as in the De Morgan laws. *)

(* ================================================================= *)
(** ** Worked Examples *)

(** We run [nnf] by hand on two formulae and check each result
    with Rocq. First, [nnf (~ (p_0 /\ ~ p_1))]:
[[
    nnf_pol true  (~ (p_0 /\ ~ p_1))
  = nnf_pol false (p_0 /\ ~ p_1)
  = nnf_pol false p_0 \/ nnf_pol false (~ p_1)
  = ~ p_0 \/ nnf_pol true p_1
  = ~ p_0 \/ p_1
]]
    Rocq checks the result: *)

Example nnf_ex1 :
  nnf (Not (And (Atom 0) (Not (Atom 1))))
  = Or (Not (Atom 0)) (Atom 1).
Proof. by []. Qed.

(** The tactic [by []] closes the goal, since Rocq evaluates both
    sides to the same formula.

    The second, longer example is [nnf (~ ~ (p_0 \/ ~ p_1))]. The two
    negations cancel and the polarity returns to [true], so the result
    is the formula under the negations, [p_0 \/ ~ p_1], unchanged. *)

Example nnf_ex2 :
  nnf (Not (Not (Or (Atom 0) (Not (Atom 1)))))
  = Or (Atom 0) (Not (Atom 1)).
Proof. by []. Qed.

(** Let's compute the normal form of a larger formula and check with
    [is_nnf] that it is in negation normal form. *)

Compute nnf (Not (And (Atom 0) (Not (Or (Atom 1) (Atom 2))))).
(* ==> Or (Not (Atom 0)) (Or (Atom 1) (Atom 2)) : form *)

Example nnf_example_is_nnf :
  is_nnf (nnf (Not (And (Atom 0) (Not (Or (Atom 1) (Atom 2)))))) = true.
Proof. by []. Qed.

(** **** Exercise: 1 star, standard (nnf_by_hand)

    Compute [nnf (Not (Or (And (Atom 0) (Atom 1)) (Not (Atom 2))))] by
    hand, then check your answer with [Compute]. *)

(* FILL IN HERE *)
(** [] *)

(** We want two properties of [nnf]: [is_nnf (nnf p) = true],
    saying that the output is always in negation normal form, and
    [equiv (nnf p) p], saying that the output is equivalent to the
    input. Unlike the equivalences above, whose proofs treat
    [eval v p] as an unknown boolean, these are claims about a
    function that recurses on [p], and case analysis does not prove
    them. The tactic [case: p] leaves goals about the unknown
    subformulae of [p], and there is no induction hypothesis to call
    upon. Both properties need
    _structural induction_ on [p], the subject of [Induction]. *)

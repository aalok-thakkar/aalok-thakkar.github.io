(** * Induction: Structural Induction on Formulas *)

(** Student copy. Each exercise below is unfinished: replace
    [(* FILL IN HERE *)] and [Admitted.] by your own proof ending in
    [Qed.]. Worked examples and explanations are unchanged. *)

(** The end of the Formulas chapter left two claims about [nnf] that
    case analysis cannot prove; this chapter proves them by structural
    induction. We keep the tactics of the previous chapters
    ([reflexivity], [unfold], [simpl], [intros], [rewrite], [destruct],
    [exact], [discriminate]) and add [induction], [injection],
    [apply], [assert], [exists], [split], [left] / [right],
    [inversion] and [lia]. Each is explained right after the first
    proof that uses it. *)

From RR Require Import formulas.
From Stdlib Require Import PeanoNat Lia.

(* ################################################################# *)
(** ** Induction on numbers *)

(** Before turning to formulas, we meet induction on a type small enough
    to read at a glance. The natural numbers have two constructors,
    [O] and [S n], and [S n] is recursive: it contains a smaller
    number [n]. To prove [P n] for every [n], it is enough to prove
    [P O] and to prove [P (S n)] from [P n]. *)

(** Observe and Infer:

    Step through the proof below.

    - After [induction n as [| n IH].], how many goals are there, and
      what does the context of the second one contain?
    - Where is [IH] used, and what does [rewrite IH.] turn the goal
      into? *)

Theorem add_0_r_example (n : nat) : n + 0 = n.
Proof.
  induction n as [| n IH].
  - reflexivity.
  - simpl.
    rewrite IH.
    reflexivity.
Qed.

(** The tactic [induction n as [| n IH]] splits the goal into one case
    per constructor. The pattern after [as] has one part per
    constructor, separated by [|], and names the new hypotheses. The
    first case ([O]) has none. The second ([S n]) gains the number
    [n] and the _induction hypothesis_ [IH : n + 0 = n], which says
    that the claim holds for the smaller number. The goal is
    [S n + 0 = S n]; [simpl] turns it into [S (n + 0) = S n], and
    [rewrite IH] finishes the job. *)

(** **** Exercise: 1 star, standard (mul_0_r_example)

    Prove [n * 0 = 0] in the same way. *)

Theorem mul_0_r_example (n : nat) : n * 0 = 0.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(* ################################################################# *)
(** ** The induction principle *)

(** Rocq generates an induction principle for every inductive type,
    with one hypothesis per constructor. For [form] it is called
    [form_ind]. *)

Check form_ind.

(** The command prints
[[
form_ind
     : forall P : form -> Prop,
       (forall x : nat, P (Atom x)) ->
       (forall p : form, P p -> P (Not p)) ->
       (forall p : form, P p -> forall q : form, P q -> P (And p q)) ->
       (forall p : form, P p -> forall q : form, P q -> P (Or p q)) ->
       forall f : form, P f
]]
    Read it top to bottom: to prove that [P] holds of every formula,
    discharge four obligations. The [Atom] case has no induction
    hypothesis; the [Not] case has one; and the [And] and [Or] cases
    have two. There is one hypothesis per constructor of the grammar,
    and one induction hypothesis per recursive argument. The recursion
    in [nnf_pol] follows the same pattern: it calls itself once for
    [Not] and twice for [And] and [Or].

    The tactic [induction p as [...]] applies [form_ind]. A first
    example: [Not p] is never equal to [p]. *)

Theorem not_neq p : Not p <> p.
Proof.
  induction p as [x | p IH | p IHp q IHq | p IHp q IHq].
  - intros E. discriminate E.
  - intros E.
    injection E as E'.
    exact (IH E').
  - intros E. discriminate E.
  - intros E. discriminate E.
Qed.

(** The pattern inside the brackets has four parts, one per
    constructor of [form]. We name the induction hypotheses, though
    only the [Not] case uses one.

    In the [Atom], [And] and [Or] cases the goal is
    [Not (Atom x) = Atom x -> False] (and so on): after [intros E],
    [E] equates two different constructors, and [discriminate E]
    closes the goal. In the [Not] case, [E : Not (Not p) = Not p].
    The tactic [injection E as E'] uses the fact that constructors are
    _injective_: [Not a = Not b] implies [a = b]. It replaces [E] by
    [E' : Not p = p], which is exactly what the induction hypothesis
    [IH : Not p <> p] refutes, so [exact (IH E')] finishes. *)

(** **** Exercise: 2 stars, standard (and_neq_l)

    Prove [forall p q, And p q <> p] and [forall p q, Or p q <> p].
    Both are structural inductions on [p]. Hint: use [injection] on
    the equation of the [And] (respectively [Or]) case; it produces
    two equations, and the induction hypothesis refutes the first. *)

Theorem and_neq_l : forall p q : form, And p q <> p.
Proof.
  (* FILL IN HERE *)
Admitted.

Theorem or_neq_l : forall p q : form, Or p q <> p.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(* ################################################################# *)
(** ** Correctness of negation normal form *)

(** *** Preservation of meaning *)

(** [nnf_pol] flips its polarity argument at every [Not], so the
    induction cannot be about a fixed polarity. The statement must
    describe what [nnf_pol b] does for _every_ [b] at once, and the
    induction must be over all polarities together. To see why, try
    the induction with [b] left in the context. *)

Theorem eval_nnf_pol_stuck v b p :
  eval v (nnf_pol b p)
  = if b then eval v p else negb (eval v p).
Proof.
  induction p as [x | p IH | p IHp q IHq | p IHp q IHq].
  - destruct b; reflexivity.
  - simpl.
    Fail rewrite IH.
    (* Rocq reports: Found no subterm matching
       "eval v (nnf_pol b p)" in the current goal. *)
Abort.

(** The induction hypothesis [IH] is about the same [b] as the goal,
    but the [Not] case needs it at [negb b]. The remedy is to move [b]
    back into the goal with [revert b] before the induction; then [IH]
    holds for every [b]. We then [intros b] again inside each case. *)

Theorem eval_nnf_pol v b p :
  eval v (nnf_pol b p)
  = if b then eval v p else negb (eval v p).
Proof.
  revert b.
  induction p as [x | p IH | p IHp q IHq | p IHp q IHq];
    intros b; simpl.
  - destruct b; reflexivity.
  - rewrite IH.
    destruct b; destruct (eval v p); reflexivity.
  - destruct b; simpl; rewrite IHp; rewrite IHq;
      destruct (eval v p); destruct (eval v q); reflexivity.
  - destruct b; simpl; rewrite IHp; rewrite IHq;
      destruct (eval v p); destruct (eval v q); reflexivity.
Qed.

(** The tactic [revert b] is the opposite of [intros]: it moves the
    hypothesis or variable [b] from the context back into the goal as
    a premise. After [revert b] the goal begins with [forall b], so
    each induction hypothesis holds for every [b], including the
    [negb b] that the [Not] case needs. The rule of thumb: if the
    induction hypothesis will be used at a different value of some
    variable than the one in the goal, [revert] that variable before
    the induction.

    Each of the four cases ends in a split on the boolean values that
    appear, followed by [reflexivity] to close the boolean equations
    by computation.

    The claim [equiv (nnf p) p] from the Formulas chapter follows at
    once. *)

Theorem nnf_equiv p : equiv (nnf p) p.
Proof.
  intros v.
  exact (eval_nnf_pol v true p).
Qed.

(** *** The output is in normal form *)

Theorem is_nnf_nnf_pol b p : is_nnf (nnf_pol b p) = true.
Proof.
  revert b.
  induction p as [x | p IH | p IHp q IHq | p IHp q IHq];
    intros b; simpl.
  - destruct b; reflexivity.
  - exact (IH (negb b)).
  - destruct b; simpl; rewrite IHp; rewrite IHq; reflexivity.
  - destruct b; simpl; rewrite IHp; rewrite IHq; reflexivity.
Qed.

(** The [Not] case is immediate: the goal is
    [is_nnf (nnf_pol (negb b) p) = true], which is the induction
    hypothesis instantiated at [negb b]. The two binary cases split on
    [b] because the output connective depends on it; in each branch,
    rewriting with the two induction hypotheses turns the goal into
    [andb true true = true], which holds by computation. *)

(** **** Exercise: 1 star, standard (is_nnf_nnf)

    Conclude [is_nnf (nnf p) = true]. *)

Theorem is_nnf_nnf p : is_nnf (nnf p) = true.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(* ################################################################# *)
(** ** Normal forms as inductive propositions *)

(** So far [Inductive] has given us _types_ such as [form]; the same
    keyword also defines _propositions_, and then the constructors are
    the inference rules for proving the proposition. The sets of
    literals, clauses and formulas in conjunctive normal form (CNF)
    are each defined by a handful of rules, which Rocq accepts
    verbatim.

    A _literal_ is an atom or the negation of an atom.
[[

     ------------- lit_atom      ------------------- lit_not
     lit (Atom x)                lit (Not (Atom x))
]]
    A _clause_ is a (possibly singleton) disjunction of literals.
[[
       lit p                  clause p    clause q
     ---------- cl_lit        -------------------- cl_or
     clause p                  clause (Or p q)
]]
    A formula is in _conjunctive normal form_ when it is a (possibly
    singleton) conjunction of clauses.
[[
     clause p                 cnf p    cnf q
     -------- cnf_cl          --------------- cnf_and
      cnf p                   cnf (And p q)
]]
    In Rocq: *)

Inductive lit : form -> Prop :=
  | lit_atom x : lit (Atom x)
  | lit_not x : lit (Not (Atom x)).

Inductive clause : form -> Prop :=
  | cl_lit p : lit p -> clause p
  | cl_or p q : clause p -> clause q -> clause (Or p q).

Inductive cnf : form -> Prop :=
  | cnf_cl p : clause p -> cnf p
  | cnf_and p q : cnf p -> cnf q -> cnf (And p q).

(** A proof that a particular formula is a clause is built with
    [apply], which applies a rule to the goal: the goal is replaced by
    the rule's premises, one new goal for each. We work from the
    conclusion upwards until the leaves are rules with no premises,
    which [exact] closes. *)

Example clause_example :
  clause (Or (Atom 0) (Not (Atom 1))).
Proof.
  apply cl_or.
  - apply cl_lit. exact (lit_atom 0).
  - apply cl_lit. exact (lit_not 1).
Qed.

(** Here [apply cl_or] leaves two goals, [clause (Atom 0)] and
    [clause (Not (Atom 1))], one for each premise of [cl_or]. Then
    [apply cl_lit] reduces each to a goal about [lit]. *)

(** **** Exercise: 1 star, standard (cnf_example)

    Prove that [And (Atom 0) (Or (Atom 1) (Not (Atom 2)))] is in
    conjunctive normal form. Hint: start with [apply cnf_and]. *)

Example cnf_example :
  cnf (And (Atom 0) (Or (Atom 1) (Not (Atom 2)))).
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** *** Induction on derivations *)

(** Because [clause p] holds only when a derivation using the two
    rules exists, to show that a property holds whenever [clause p]
    holds it is enough to show that each rule preserves that property.
    This is _induction on the derivation_, and [induction] performs it
    when applied to a hypothesis whose type is an inductive
    proposition.

    Observe and Infer: step through the proof below.

    - How many goals does [induction H] produce, and why that many?
    - Which of them has an induction hypothesis, and what does it
      say? *)

Theorem clause_is_nnf p : clause p -> is_nnf p = true.
Proof.
  intros H.
  induction H as [p Hl | p q Hp IHp Hq IHq].
  - destruct Hl; reflexivity.
  - simpl.
    rewrite IHp.
    rewrite IHq.
    reflexivity.
Qed.

(** There are two goals, one for each rule of [clause]. In the first
    ([cl_lit]) the premise is [Hl : lit p]; case analysis on [Hl]
    leaves the two forms of literal, and each is in negation normal
    form by computation. In the second ([cl_or]) the premises are
    [Hp : clause p] and [Hq : clause q], with induction hypotheses
    [IHp : is_nnf p = true] and [IHq : is_nnf q = true]. The goal
    [is_nnf (Or p q) = true] simplifies to
    [andb (is_nnf p) (is_nnf q) = true], which the two rewrites reduce
    to [andb true true = true]. *)

(** **** Exercise: 2 stars, standard (cnf_is_nnf)

    Prove [cnf p -> is_nnf p = true], by induction on the derivation,
    using [clause_is_nnf]. Hint: in the first case, [apply] the lemma
    [clause_is_nnf]. *)

Theorem cnf_is_nnf p : cnf p -> is_nnf p = true.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** *** Inversion *)

(** If [lit (Not p)] holds, its derivation must end in [lit_not],
    since [lit_atom] concludes only about an [Atom]; so [p] is itself
    an [Atom]. The tactic [inversion] carries out this reasoning: given
    a hypothesis whose type is an inductive proposition, it produces
    one goal for each rule whose conclusion could match, with the
    premises of that rule as new hypotheses.

    Observe and Infer: step through the two proofs below.

    - After [inversion H.] in [lit_not_inv], what does the context
      contain, and how did [p] change?
    - After [inversion H.] in [not_lit_and], why are there no goals
      left? *)

Theorem lit_not_inv p : lit (Not p) -> exists x, p = Atom x.
Proof.
  intros H.
  inversion H.
  exists x.
  reflexivity.
Qed.

Theorem not_lit_and p q : ~ lit (And p q).
Proof.
  intros H.
  inversion H.
Qed.

(** In [lit_not_inv] only [lit_not] matches, so [inversion H] leaves
    one goal, in which it has replaced [p] by [Atom x]. The goal is
    now [exists x0, Atom x = Atom x0]. The tactic [exists x] supplies
    a witness for the existential, and the goal becomes
    [Atom x = Atom x], which [reflexivity] closes.

    For [not_lit_and] no rule can conclude [lit (And p q)], so
    [inversion] leaves no goals. The same reasoning drives the proofs
    about the typing and reduction relations of the next two
    chapters. *)

(** [inversion] helps only when the claim is true. Here is a false one:
    [Not (Atom x)] _is_ a literal. Inversion finds the rule [lit_not]
    that matches, and the goal that remains is [False], which no
    tactic can close. *)

Example wrong_inversion x : ~ lit (Not (Atom x)).
Proof.
  intros H.
  inversion H.
  Fail reflexivity.
  (* Rocq reports: Cannot find a relation to rewrite. That is, the
     goal [False] is not an equation, and no hypothesis contradicts
     the premises. *)
Abort.

(** A disjunction goal is proved by choosing a side with [left] or
    [right]; the other side is then forgotten. For instance, every
    boolean is [true] or [false]. *)

Theorem bool_cases (b : bool) : b = true \/ b = false.
Proof.
  destruct b.
  - left. reflexivity.
  - right. reflexivity.
Qed.

(** **** Exercise: 2 stars, standard (lit_cases)

    Prove that a literal is an atom or the negation of an atom. Hint:
    use [inversion], then [exists], then [left] or [right]. *)

Theorem lit_cases p :
  lit p -> exists x, p = Atom x \/ p = Not (Atom x).
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** **** Exercise: 2 stars, standard (clause_not_and)

    Prove [clause p -> forall q r, p <> And q r], by induction on the
    derivation and [inversion] on the literal case. *)

Theorem clause_not_and p : clause p -> forall q r, p <> And q r.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(* ################################################################# *)
(** ** Scaffolding the Tseitin transformation *)

(** Translating a formula to an equivalent formula in conjunctive
    normal form can make it exponentially larger. The Tseitin
    transformation produces a CNF formula, only linearly larger than
    the input, that is satisfiable exactly when the input is. Every
    subformula [phi] of the input [p] gets a representing atom
    [a_phi]: an atom represents itself, and each non-atomic subformula
    gets a fresh atom [a_phi] together with clauses forcing [a_phi] to
    be true exactly when [phi] is. The output is the conjunction of
    all these clauses with the single clause [a_p]. Defining the
    transformation and proving that it preserves satisfiability are
    the last exercises of the chapter. *)

(** *** Clauses and CNF as data *)

(** The propositions [lit], [clause] and [cnf] above say which
    formulas have a given form. To compute with CNF we also need it as
    _data_: a literal is a pair of a sign and an atom, a clause is a
    list of literals, and a CNF is a list of clauses. The list type of
    a clause is called [clausel] to keep it apart from the proposition
    [clause]. *)

Open Scope list_scope.

Definition literal := (bool * nat)%type.
Definition clausel := list literal.
Definition cnfl := list clausel.

(** [Open Scope list_scope] makes the list notation [::] available,
    and [%type] tells Rocq to read [*] as the product of two types
    rather than as multiplication.

    A literal [(true, x)] stands for [p_x], and [(false, x)] for
    [~ p_x]. A list of literals represents their disjunction, and a
    list of clauses their conjunction. We evaluate these
    representations against a valuation. *)

Definition eval_lit (v : valuation) (l : literal) : bool :=
  let (s, x) := l in if s then v x else negb (v x).

Fixpoint eval_clausel (v : valuation) (c : clausel) : bool :=
  match c with
  | nil => false
  | l :: c => orb (eval_lit v l) (eval_clausel v c)
  end.

Fixpoint eval_cnfl (v : valuation) (cs : cnfl) : bool :=
  match cs with
  | nil => true
  | c :: cs => andb (eval_clausel v c) (eval_cnfl v cs)
  end.

(** An empty clause represents falsity, and an empty CNF represents
    truth. *)

(** *** Fresh atoms *)

(** The transformation needs a supply of atoms not used in the input.
    We read off the largest atom that occurs in a formula and start
    naming fresh ones beyond it. [Nat.max] returns the larger of two
    numbers. *)

Fixpoint max_atom (p : form) : nat :=
  match p with
  | Atom x => x
  | Not p => max_atom p
  | And p q | Or p q => Nat.max (max_atom p) (max_atom q)
  end.

(** *** Helper facts: [assert], [lia] and [split] *)

(** Proofs about [max_atom] need a little arithmetic. Three tactics
    cover it. [lia] proves linear arithmetic over [nat], [assert] states
    a helper fact and proves it on the spot, and [split] breaks a
    conjunction goal into two goals. *)

(** Observe and Infer:

    Step through the two examples below.

    - In [max_atom_and_left], what does [simpl in H] do to [H], and what
      does [lia] then use to close the goal?
    - In [max_both], which hypotheses does the context hold just before
      [split], and what are the two goals it produces? *)

Example max_atom_and_left p q n :
  max_atom (And p q) < n -> max_atom p < n.
Proof.
  intros H.
  simpl in H.
  lia.
Qed.

Example max_both (a b n : nat) :
  Nat.max a b < n -> a < n /\ b < n.
Proof.
  intros H.
  assert (Ha : a < n) by lia.
  assert (Hb : b < n) by lia.
  split.
  - exact Ha.
  - exact Hb.
Qed.

(** The tactic [lia] closes a goal made of [=], [<], [<=], [+], [Nat.max]
    and similar on [nat], using the hypotheses in the context. In
    [max_atom_and_left], [simpl in H] first unfolds [max_atom], so that
    [H : Nat.max (max_atom p) (max_atom q) < n]; [lia] then knows that a
    maximum below [n] bounds both arguments.

    The tactic [assert (Ha : T) by tac] states a helper fact [T], proves
    it with [tac], and adds [Ha : T] to the context. Use it when a later
    step, such as applying an induction hypothesis, needs exactly [T].
    Written [assert (Ha : T).], it instead leaves [T] as a new goal to
    prove first.

    The tactic [split] turns a goal [A /\ B] into two goals, [A] and
    [B]. Each is closed under its own bullet. *)

(** **** Exercise: 1 star, standard (max_both_or)

    Prove the same for [Or]: [max_atom (Or p q) < n] gives
    [max_atom p < n] and [max_atom q < n]. Hint: [simpl in H], then
    [split] and [lia] on each goal. *)

Theorem max_both_or p q n :
  max_atom (Or p q) < n -> max_atom p < n /\ max_atom q < n.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** **** Exercise: 2 stars, standard (eval_agree)

    Prove that if [max_atom p < n] and [v w : valuation] agree on
    every atom below [n], then [eval v p = eval w p]. "Agree on every
    atom below [n]" is [forall x, x < n -> v x = w x]. The proof is
    structural induction on [p]; the binary cases need a short
    arithmetic step, which [lia] can do. The cases for [Atom], [Not] and [And] are given; complete the [Or] case, which is like [And]. *)

Theorem eval_agree p n v w :
  max_atom p < n ->
  (forall x, x < n -> v x = w x) ->
  eval v p = eval w p.
Proof.
  intros Hp Hvw.
  revert Hp.
  induction p as [x | p IH | p IHp q IHq | p IHp q IHq]; intros Hp; simpl.
  - (* Atom *)
    apply Hvw.
    exact Hp.
  - (* Not *)
    rewrite (IH Hp).
    reflexivity.
  - (* And *)
    simpl in Hp.
    assert (Hp1 : max_atom p < n) by lia.
    assert (Hq1 : max_atom q < n) by lia.
    rewrite (IHp Hp1).
    rewrite (IHq Hq1).
    reflexivity.
  - (* Or *)
    (* FILL IN HERE *)
    admit.
Admitted.
(** [] *)

(** In [eval_agree], [assert] and [lia] derive [max_atom p < n] and
    [max_atom q < n] from the hypothesis before the induction hypotheses
    are applied, as in [max_both] above. *)

(** *** Satisfiability *)

(** A formula is _satisfiable_ when some valuation makes it true; a
    CNF is _satisfiable_ when some valuation makes every clause
    true. *)

Definition sat (p : form) : Prop :=
  exists v, eval v p = true.

Definition sat_cnf (cs : cnfl) : Prop :=
  exists v, eval_cnfl v cs = true.

(** Two formulas, or a formula and a CNF, are _equisatisfiable_ when
    one is satisfiable if and only if the other is. Equivalence
    implies equisatisfiability, but not the other way around; the
    Tseitin construction yields something weaker than equivalence with
    the input. *)

(** Two worked examples. The first proves a formula satisfiable by
    giving a valuation: [unfold sat] exposes the [exists], and
    [exists w] supplies the witness [w]. The second proves an
    equivalence of statements ([<->]): [split] gives the two
    directions, and [intros [v Hv]] opens an existential hypothesis,
    naming the witness [v] and the proof [Hv] at once. *)

Example sat_atom : sat (Atom 0).
Proof.
  unfold sat.
  exists (fun _ => true).
  reflexivity.
Qed.

Example sat_not_not p : sat (Not (Not p)) <-> sat p.
Proof.
  split; intros [v Hv]; exists v.
  - simpl in Hv.
    rewrite Bool.negb_involutive in Hv.
    exact Hv.
  - simpl.
    rewrite Bool.negb_involutive.
    exact Hv.
Qed.

(** **** Exercise: 1 star, standard (equiv_equisat)

    Prove that equivalence implies equisatisfiability: if
    [equiv p q], then [sat p <-> sat q]. *)

Theorem equiv_equisat p q : equiv p q -> sat p <-> sat q.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** **** Exercise: 1 star, standard (tseitin_or)

    For each non-atomic subformula [phi] the transformation introduces
    a fresh atom [a_phi] and a few clauses. For [phi = ~ psi] with
    representative [a_psi], the clauses are [~ a_phi \/ ~ a_psi] and
    [a_phi \/ a_psi]. For [phi = psi /\ chi] with representatives
    [a_psi] and [a_chi], the clauses are [~ a_phi \/ a_psi],
    [~ a_phi \/ a_chi] and [a_phi \/ ~ a_psi \/ ~ a_chi]. Write out
    the clauses for [phi = psi \/ chi], on paper. *)

(** FILL IN HERE *)
(** [] *)

(** **** Exercise: 2 stars, standard (tseitin)

    Complete [tseitin] below. It returns a triple [(a, n', cs)]: [a]
    is the atom that represents [p] ([x] itself for [Atom x], a
    fresh atom otherwise), [n'] is the next unused atom, and [cs]
    is the list of clauses for [p] and its subformulas. The cases
    for [Atom], [Not] and [And] are given, and so is [tseitin_cnf].
    Write the [Or] case: recurse twice as in [And], and use the
    clauses you found in [tseitin_or]. Test your definition with
    the [Compute] below and check the output by hand. *)

Fixpoint tseitin (p : form) (n : nat) : nat * nat * cnfl :=
  match p with
  | Atom x => (x, n, nil)
  | Not p =>
      let '(a, n, cs) := tseitin p n in
      (n, S n, ((false, n) :: (false, a) :: nil)
               :: ((true, n) :: (true, a) :: nil) :: cs)
  | And p q =>
      let '(a, n, cs) := tseitin p n in
      let '(b, n, ds) := tseitin q n in
      (n, S n, ((false, n) :: (true, a) :: nil)
               :: ((false, n) :: (true, b) :: nil)
               :: ((true, n) :: (false, a) :: (false, b) :: nil)
               :: cs ++ ds)
  | Or p q =>
      let '(a, n, cs) := tseitin p n in
      let '(b, n, ds) := tseitin q n in
      (* FILL IN HERE *)
      (n, n, nil)
  end.

Definition tseitin_cnf (p : form) : cnfl :=
  let '(a, _, cs) := tseitin p (S (max_atom p)) in
  ((true, a) :: nil) :: cs.

Compute tseitin_cnf (Not (And (Atom 0) (Atom 1))).

(** FILL IN HERE *)
(** [] *)

(** **** Exercise: 1 star, standard (upd_and_append)

    The correctness proof for [tseitin] changes a valuation at one
    atom, and evaluates a CNF made by appending two lists of clauses.
    The function [upd w y b] is the valuation [w] with atom [y] set to
    [b]. Prove three small facts about it. Hints: [unfold upd] for the
    first two, with [Nat.eqb_refl] and [Nat.eqb_neq]; [induction cs] for
    the third. *)

Definition upd (w : valuation) (y : nat) (b : bool) : valuation :=
  fun x => if Nat.eqb x y then b else w x.

Lemma upd_eq w y b : upd w y b y = b.
Proof.
  (* FILL IN HERE *)
Admitted.

Lemma upd_lt w y b x : x < y -> upd w y b x = w x.
Proof.
  (* FILL IN HERE *)
Admitted.

Lemma eval_cnfl_app v cs ds :
  eval_cnfl v (cs ++ ds) = andb (eval_cnfl v cs) (eval_cnfl v ds).
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** **** Exercise: 2 stars, standard (tseitin_counter)

    The atoms [tseitin] uses are fresh, which rests on two facts:
    [tseitin_le] says the counter never decreases, and [tseitin_lt]
    says that the representative atom of [p] lies below the new
    counter. Complete the proof of [tseitin_le], whose [Atom] and [Not]
    cases are given: the [And] and [Or] cases have the same shape as
    [Not] but call the induction hypothesis twice. Then prove
    [tseitin_lt], which needs no induction, only [destruct p] and
    [injection]. In both, [destruct (tseitin p n) as [[a1 n1] cs1]] names
    the three parts of the result, and [lia] finishes the arithmetic. If
    you changed the [Or] case of [tseitin], these lemmas check your
    definition. *)

Lemma tseitin_le {p n a n' cs} :
  tseitin p n = (a, n', cs) -> n <= n'.
Proof.
  revert n a n' cs.
  induction p as [x | p IH | p IHp q IHq | p IHp q IHq];
    intros n a n' cs; simpl.
  - (* Atom *)
    intros Ht.
    injection Ht as _ <- _.
    apply le_n.
  - (* Not *)
    destruct (tseitin p n) as [[a1 n1] cs1] eqn:E.
    intros Ht.
    injection Ht as _ <- _.
    assert (H1 := IH n a1 n1 cs1 E).
    lia.
  - (* And *)
    (* FILL IN HERE *)
    admit.
Admitted.

Lemma tseitin_lt {p n a n' cs} :
  max_atom p < n -> tseitin p n = (a, n', cs) -> a < n'.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** Three further lemmas are given, with their proofs left out because
    they are long. [tseitin_sound] says that if a valuation [w] satisfies
    the clauses produced for [p], then [w] gives the representative atom
    of [p] the value of [p]. [tseitin_local] says that two valuations
    that agree on the atoms below [n] evaluate the clauses of [p]
    alike. [tseitin_complete] says that any valuation for [p] can be
    extended to the fresh atoms so that it satisfies all the clauses and
    gives the representative atom the value of [p]. *)

Lemma tseitin_sound {p n a n' cs w} :
  tseitin p n = (a, n', cs) -> eval_cnfl w cs = true -> w a = eval w p.
Proof.
Admitted.

Lemma tseitin_local {p n a n' cs w w'} :
  max_atom p < n -> tseitin p n = (a, n', cs) ->
  (forall x, x < n' -> w x = w' x) ->
  eval_cnfl w cs = eval_cnfl w' cs.
Proof.
Admitted.

Lemma tseitin_complete {p n a n' cs} v :
  max_atom p < n -> tseitin p n = (a, n', cs) ->
  exists w, (forall x, x < n -> w x = v x)
            /\ w a = eval v p /\ eval_cnfl w cs = true.
Proof.
Admitted.

(** **** Exercise: 2 stars, standard (tseitin_equisat)

    Prove that [tseitin_cnf p] is satisfiable exactly when [p] is. The
    first direction, from [sat p], is given: it extends the valuation
    with [tseitin_complete]. For the second, from [sat_cnf], use
    [tseitin_sound]: the valuation that satisfies the CNF already gives
    the root atom the value of [p]. Hint: look at the unit clause
    [(true, a) :: nil] that [tseitin_cnf] puts first, and use
    [destruct (w a) eqn:Ha]. *)

Theorem tseitin_equisat p : sat p <-> sat_cnf (tseitin_cnf p).
Proof.
  unfold tseitin_cnf.
  destruct (tseitin p (S (max_atom p))) as [[a n'] cs] eqn:E.
  split.
  - (* sat p -> sat_cnf *)
    intros [v Hv].
    destruct (tseitin_complete v (le_n _) E) as [w [_ [Ha Hcs]]].
    exists w.
    simpl.
    rewrite Ha.
    rewrite Hv.
    rewrite Hcs.
    reflexivity.
  - (* sat_cnf -> sat *)
    (* FILL IN HERE *)
    admit.
Admitted.
(** [] *)

(** A reference card for the tactics introduced in this chapter:
    - [induction x as [...]]: prove a goal by structural induction on a
      value [x] (or on a derivation [H : R ...]); the pattern names the
      variables and induction hypotheses of each case. Use [revert y]
      first when the induction hypothesis is needed at another [y].
    - [revert H]: move [H] from the context back into the goal.
    - [injection E as E']: from [C a = C b], derive [a = b].
    - [apply L]: replace the goal by the premises of the lemma or rule
      [L].
    - [assert (H : T) by tac]: prove a helper fact [T] and add it.
    - [exists w]: give a witness for an existential goal.
    - [split]: turn a goal [A /\ B] or [A <-> B] into two goals.
    - [left] / [right]: choose a side of a disjunction goal.
    - [inversion H]: case analysis on an inductive hypothesis [H],
      one goal per rule that could apply.
    - [lia]: linear arithmetic over [nat].

    Coming in later chapters: [subst], [congruence], and [inversion] on
    typing and reduction derivations. *)

(** The next chapter, [stlc.v], defines the simply typed lambda
    calculus and proves facts about its reduction and typing
    relations, using [inversion] and induction on derivations. *)

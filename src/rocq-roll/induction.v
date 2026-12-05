(** * Induction: Structural Induction on Formulae *)

(** Two claims about [nnf] at the end of [Basics] cannot be proved by
    case analysis. We prove them here by structural induction.

    The proofs use the definitions of [Basics]. The [lia] tactic,
    loaded by the last import line, proves goals of linear arithmetic
    over [nat], such as [x < n] from [Nat.max x y < n]; the Tseitin
    exercises at the end use it. *)

(* ################################################################# *)
(** * Separate Compilation *)

(** This file imports [Basics], so Rocq needs a compiled copy of
    [basics.v] before it can process this file. Inside the folder, the
    command [rocq compile -Q . RR basics.v] compiles it; alternatively,
    [rocq makefile -f _RocqProject -o Makefile] followed by [make]
    compiles every chapter. The [_RocqProject] file maps the folder to
    the prefix [RR], which is why the import line reads
    [From RR Require Import basics]. *)

From Corelib Require Import ssreflect.
From RR Require Import basics.
From Stdlib Require Import PeanoNat Lia.

(* ################################################################# *)
(** * The Induction Principle *)

(** Rocq generates an induction principle for every inductive type,
    with one case per constructor. For [form] it is called
    [form_ind]. *)

Check form_ind.
(* ==> form_ind
         : forall P : form -> Prop,
           (forall x : nat, P (Atom x)) ->
           (forall p : form, P p -> P (Not p)) ->
           (forall p : form, P p -> forall q : form, P q -> P (And p q)) ->
           (forall p : form, P p -> forall q : form, P q -> P (Or p q)) ->
           forall f : form, P f *)

(** Read it top to bottom: to prove that [P] holds of every formula,
    we prove the four cases. In each case, an _induction hypothesis_ is
    an assumption that [P] holds of a recursive argument, such as [P p]
    in the [Not] case. The [Atom] case has no induction hypothesis; the
    [Not] case has one; and the [And] and [Or] cases have two, one per
    recursive argument. The recursion
    in [nnf_pol] follows the same pattern: it calls itself once for
    [Not] and twice for [And] and [Or].

    The [elim] tactic applies an induction principle. For example,
    [Not p] is never equal to [p]. *)

Theorem not_neq p : Not p <> p.
Proof.
  elim: p => [x | p IH | p _ q _ | p _ q _].
  - discriminate.
  - move=> [E]. exact: IH E.
  - discriminate.
  - discriminate.
Qed.

(** [elim: p => [...]] applies [form_ind] and introduces the
    hypotheses for each case. The pattern inside the brackets has four
    parts separated by [|], one per constructor. In the [Not] case we
    name the induction hypothesis [IH]; in the [And] and [Or] cases
    [discriminate] needs neither induction hypothesis, so we discard
    both with [_].

    The proof then handles the four cases in turn. In the [Atom],
    [And] and [Or] cases, the goal is an equation between distinct
    constructors ([Not (Atom x) = Atom x], and so on), which
    [discriminate] closes at once. In the [Not] case the goal is
    [Not (Not p) = Not p]; [move=> [E]] introduces the equation and
    takes it apart with injectivity to yield [E : Not p = p], the
    equation that the induction hypothesis [IH] refutes, so
    [exact: IH E] finishes. *)

(** **** Exercise: 2 stars, standard (and_neq_l)

    Prove [forall p q, And p q <> p] and [forall p q, Or p q <> p].
    Hint: both are structural inductions on [p]; the second argument
    of [And] and [Or] plays no role, so your pattern can discard its
    induction hypothesis with [_]. *)

Theorem and_neq_l : forall p q : form, And p q <> p.
Proof.
  (* FILL IN HERE *) Admitted.

Theorem or_neq_l : forall p q : form, Or p q <> p.
Proof.
  (* FILL IN HERE *) Admitted.
(** [] *)

(* ################################################################# *)
(** * Correctness of Negation Normal Form *)

(* ================================================================= *)
(** ** Preservation of Meaning *)

(** [nnf_pol] flips its polarity argument at every [Not], so an
    induction hypothesis about a fixed polarity is not enough. The
    statement describes what [nnf_pol b] does for _every_ [b] at
    once. *)

Theorem eval_nnf_pol v b p :
  eval v (nnf_pol b p)
  = if b then eval v p else negb (eval v p).
Proof.
  (* FILL IN HERE *) Admitted.

(** Writing [elim: p b] first generalises the goal over [b] and then
    does the induction on [p], so each induction hypothesis holds for
    every [b], including the [negb b] that the [Not] case needs. The
    pattern then reintroduces [b] inside each case. As a rule of
    thumb, if the induction hypothesis will be used at a different value of
    some variable than the one in the goal, generalise that variable
    before the induction.

    Each of the four cases ends in a short case split on the boolean
    values that appear, followed by [by] to close the boolean
    equations by computation.

    The claim [equiv (nnf p) p] from [Basics] follows at once. *)

Theorem nnf_equiv p : equiv (nnf p) p.
Proof.
  (* FILL IN HERE *) Admitted.

(* ================================================================= *)
(** ** The Output Is in Normal Form *)

(** The second claim is proved the same way, by induction on [p] for
    every [b]. *)

Theorem is_nnf_nnf_pol b p : is_nnf (nnf_pol b p) = true.
Proof.
  (* FILL IN HERE *) Admitted.

(** The [Not] case is immediate: the goal is
    [is_nnf (nnf_pol (negb b) p) = true], which is the induction
    hypothesis instantiated at [negb b]. The two binary cases split on
    [b] because the output connective depends on it; in each branch,
    rewriting with the two induction hypotheses turns the goal into
    [andb true true = true], which holds by computation. *)

(** **** Exercise: 1 star, standard (is_nnf_nnf)

    Prove [is_nnf (nnf p) = true]. *)

Theorem is_nnf_nnf p : is_nnf (nnf p) = true.
Proof.
  (* FILL IN HERE *) Admitted.
(** [] *)

(* ################################################################# *)
(** * Normal Forms as Inductive Propositions *)

(** So far we have used [Inductive] to define _types_ such as [form];
    the same keyword also defines _propositions_, and then the
    constructors are the inference rules for proving the proposition.
    The sets of literals, clauses and formulae in conjunctive normal
    form (CNF) are each defined by a handful of rules, which Rocq
    accepts verbatim.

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
    In Rocq these rules read as follows. *)

Inductive lit : form -> Prop :=
  | lit_atom x : lit (Atom x)
  | lit_not x : lit (Not (Atom x)).

Inductive clause : form -> Prop :=
  | cl_lit p : lit p -> clause p
  | cl_or p q : clause p -> clause q -> clause (Or p q).

Inductive cnf : form -> Prop :=
  | cnf_cl p : clause p -> cnf p
  | cnf_and p q : cnf p -> cnf q -> cnf (And p q).

(** We prove that a particular formula is a clause with [apply:] and
    [exact:], applying the rules from the conclusion upwards until the
    leaves are axioms (rules with no premises). *)

Example clause_example :
  clause (Or (Atom 0) (Not (Atom 1))).
Proof.
  apply: cl_or.
  - apply: cl_lit. exact: lit_atom.
  - apply: cl_lit. exact: lit_not.
Qed.

(* ================================================================= *)
(** ** Induction on Derivations *)

(** Because [clause p] holds only when a derivation using the two
    rules exists, to show that a property holds whenever [clause p]
    holds it is enough to show that each rule preserves that property.
    This is _induction on the derivation_, and the [elim] tactic
    performs it when applied to a hypothesis whose type is an
    inductive proposition. *)

Theorem clause_is_nnf p : clause p -> is_nnf p = true.
Proof.
  (* FILL IN HERE *) Admitted.

(** The [{p}] clears the original [p] from the context, since each
    case binds a new [p] to the formula that its rule concludes
    about. In the [cl_or] case the pattern names the two subformulae
    [p] and [q], then, for each premise [clause p] and [clause q], the
    premise itself (discarded with [_]) followed by its induction
    hypothesis. *)

(** **** Exercise: 2 stars, standard (cnf_is_nnf)

    Prove [cnf p -> is_nnf p = true]. Hint: use induction on the
    derivation and [clause_is_nnf]. *)

Theorem cnf_is_nnf p : cnf p -> is_nnf p = true.
Proof.
  (* FILL IN HERE *) Admitted.
(** [] *)

(* ================================================================= *)
(** ** Inversion *)

(** If [lit (Not p)] holds, its derivation must end in [lit_not],
    since [lit_atom] concludes only about an [Atom]; so [p] is itself
    an [Atom]. The [inversion] tactic carries out this reasoning. Given
    a hypothesis whose type is an inductive proposition, it produces
    one goal for each rule whose conclusion could match, with the
    premises of that rule as new hypotheses. *)

Theorem lit_not_inv p : lit (Not p) -> exists x, p = Atom x.
Proof.
  move=> H.
  inversion H.
  by exists x.
Qed.

Theorem not_lit_and p q : ~ lit (And p q).
Proof. move=> H. inversion H. Qed.

(** In [lit_not_inv] only [lit_not] matches, so [inversion H] leaves
    one goal, in which it has replaced [p] by [Atom x]; [exists x]
    then closes it.

    For [not_lit_and] no rule can conclude [lit (And p q)], so
    [inversion] leaves no goals. The same reasoning drives the proofs
    about the typing and reduction relations in [Stlc] and
    [Safety]. *)

(** **** Exercise: 2 stars, standard (clause_not_and)

    Prove [clause p -> forall q r, p <> And q r]. Hint: use induction
    on the derivation, and [inversion] in the literal case. *)

Theorem clause_not_and p : clause p -> forall q r, p <> And q r.
Proof.
  (* FILL IN HERE *) Admitted.
(** [] *)

(* ################################################################# *)
(** * Scaffolding the Tseitin Transformation *)

(** Translating a formula to an equivalent formula in conjunctive
    normal form can make it exponentially larger. The Tseitin
    transformation produces a CNF formula, only linearly larger than
    the input, that is satisfiable exactly when the input is. Every
    subformula [phi] of the input [p] gets a representative, an atom
    [a_phi]. An atom represents itself, and each non-atomic subformula
    gets a fresh atom [a_phi] (one not used in the input) together
    with clauses forcing [a_phi] to be true exactly when [phi] is. The output is the conjunction of
    all these clauses with the single clause [a_p]. In the last two
    exercises you define the transformation and prove that it
    preserves satisfiability. *)

(* ================================================================= *)
(** ** Clauses and CNF as Data *)

(** The propositions [lit], [clause] and [cnf] above say which
    formulae have a given form. To compute with CNF we also need it as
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

(* ================================================================= *)
(** ** Fresh Atoms *)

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

(** **** Exercise: 3 stars, standard (eval_agree)

    Prove that if [max_atom p < n] and [v w : valuation] agree on
    every atom below [n], then [eval v p = eval w p]. "Agree on every
    atom below [n]" is [forall x, x < n -> v x = w x]. Hint: use
    structural induction on [p]; the binary cases need a short
    arithmetic step, which [lia] can do. *)

Theorem eval_agree p n v w :
  max_atom p < n ->
  (forall x, x < n -> v x = w x) ->
  eval v p = eval w p.
Proof.
  (* FILL IN HERE *) Admitted.
(** [] *)

(* ================================================================= *)
(** ** Satisfiability *)

(** A formula is _satisfiable_ when some valuation makes it true; a
    CNF is _satisfiable_ when some valuation makes every clause
    true. *)

Definition sat (p : form) : Prop :=
  exists v, eval v p = true.

Definition sat_cnf (cs : cnfl) : Prop :=
  exists v, eval_cnfl v cs = true.

(** Two formulae, or a formula and a CNF, are _equisatisfiable_ when
    one is satisfiable if and only if the other is. Equivalence
    implies equisatisfiability, but not the other way around; the
    Tseitin transformation yields a CNF that is equisatisfiable with
    the input but in general not equivalent to it. *)

(** **** Exercise: 1 star, standard (equiv_equisat)

    Prove that equivalence implies equisatisfiability: if
    [equiv p q], then [sat p <-> sat q]. *)

Theorem equiv_equisat p q : equiv p q -> sat p <-> sat q.
Proof.
  (* FILL IN HERE *) Admitted.
(** [] *)

(** **** Exercise: 1 star, standard (tseitin_or)

    For each non-atomic subformula [phi] the transformation introduces
    a fresh atom [a_phi] and a few clauses. For [phi = ~ psi] with
    representative [a_psi], the clauses are [~ a_phi \/ ~ a_psi] and
    [a_phi \/ a_psi]. For [phi = psi /\ chi] with representatives
    [a_psi] and [a_chi], the clauses are [~ a_phi \/ a_psi],
    [~ a_phi \/ a_chi] and [a_phi \/ ~ a_psi \/ ~ a_chi]. Write out
    the clauses for [phi = psi \/ chi], on paper. *)

(* FILL IN HERE *)
(** [] *)

(** **** Exercise: 3 stars, standard (tseitin)

    Fill in the definition of [tseitin] below. It returns a triple
    [(a, n', cs)]: [a] is the atom that represents [p] ([x] itself for
    [Atom x], a fresh atom otherwise), [n'] is the next unused atom,
    and [cs] is the list of clauses for [p] and its subformulae. On
    [Atom x], return [(x, n, nil)]. On [Not p], recursively transform
    [p] with [n] to get [(a, n', cs)], and return
    [(n', S n', cl1 :: cl2 :: cs)] where [cl1] and [cl2] are the two
    clauses above. The binary cases are similar but recurse twice; use
    the output atoms of the two recursive calls to build the clauses.

    Then fill in the definition of [tseitin_cnf : form -> cnfl],
    which starts the recursion at [S (max_atom p)] and prefixes, for
    the root, the unit clause whose only literal is [(true, a)].

    Test your definition with the [Compute] below and check the output
    by hand. *)

Fixpoint tseitin (p : form) (n : nat) : nat * nat * cnfl
  (* REPLACE THIS LINE WITH ":= _your_definition_ ." *). Admitted.

Definition tseitin_cnf (p : form) : cnfl
  (* REPLACE THIS LINE WITH ":= _your_definition_ ." *). Admitted.

Compute tseitin_cnf (Not (And (Atom 0) (Atom 1))).

(* FILL IN HERE *)
(** [] *)

(** **** Exercise: 4 stars, advanced (tseitin_equisat)

    Prove that [sat p <-> sat_cnf (tseitin_cnf p)]. The forward
    direction extends a satisfying valuation for [p] to the fresh
    atoms by setting each [a_phi] to the value of [phi] under the
    valuation; the backward direction shows that a satisfying
    valuation for the CNF, unchanged, also satisfies [p], because the
    clauses force each [a_phi] to the value of [phi]. Both directions
    go through by structural induction on [p]; the forward direction
    needs [eval_agree]. This is longer than the other exercises, and
    may well be done after the course.

    One route goes through the lemmas below. [upd w y b] is the
    valuation [w] with atom [y] set to [b]. [tseitin_sound] says that
    the clauses force the representative of [p] to have the value of
    [p], which gives the backward direction. [tseitin_le],
    [tseitin_lt] and [tseitin_local] say that [tseitin] only uses
    atoms below the next unused atom, and [tseitin_complete] builds
    the extended valuation for the forward direction. *)

Definition upd (w : valuation) (y : nat) (b : bool) : valuation :=
  fun x => if Nat.eqb x y then b else w x.

Lemma upd_eq w y b : upd w y b y = b.
Proof.
  (* FILL IN HERE *) Admitted.

Lemma upd_lt w y b x : x < y -> upd w y b x = w x.
Proof.
  (* FILL IN HERE *) Admitted.

Lemma eval_cnfl_app v cs ds :
  eval_cnfl v (cs ++ ds) = andb (eval_cnfl v cs) (eval_cnfl v ds).
Proof.
  (* FILL IN HERE *) Admitted.

Lemma tseitin_sound {p n a n' cs w} :
  tseitin p n = (a, n', cs) -> eval_cnfl w cs = true -> w a = eval w p.
Proof.
  (* FILL IN HERE *) Admitted.

Lemma tseitin_le {p n a n' cs} :
  tseitin p n = (a, n', cs) -> n <= n'.
Proof.
  (* FILL IN HERE *) Admitted.

Lemma tseitin_lt {p n a n' cs} :
  max_atom p < n -> tseitin p n = (a, n', cs) -> a < n'.
Proof.
  (* FILL IN HERE *) Admitted.

Lemma tseitin_local {p n a n' cs w w'} :
  max_atom p < n -> tseitin p n = (a, n', cs) ->
  (forall x, x < n' -> w x = w' x) ->
  eval_cnfl w cs = eval_cnfl w' cs.
Proof.
  (* FILL IN HERE *) Admitted.

Lemma tseitin_complete {p n a n' cs} v :
  max_atom p < n -> tseitin p n = (a, n', cs) ->
  exists w, (forall x, x < n -> w x = v x)
            /\ w a = eval v p /\ eval_cnfl w cs = true.
Proof.
  (* FILL IN HERE *) Admitted.

Theorem tseitin_equisat p : sat p <-> sat_cnf (tseitin_cnf p).
Proof.
  (* FILL IN HERE *) Admitted.
(** [] *)

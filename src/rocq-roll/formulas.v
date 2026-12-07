(** * Formulas: Propositional Logic and Equivalence *)

(** Student copy. Each exercise below is unfinished: replace
    [(* FILL IN HERE *)] and [Admitted.] by your own proof ending in
    [Qed.]. Worked examples and explanations are unchanged. *)

(** This chapter continues from [basics.v] and uses the same tactics:
    [reflexivity], [unfold], [simpl], [intros], [rewrite], [destruct],
    [exact] and [discriminate]. The running example is propositional
    logic: we define a type of formulas, a function that evaluates a
    formula under a valuation, and a notion of logical equivalence,
    and we prove a handful of short facts about them. It uses the
    prelude's [bool], with constructors [true] and [false] and
    operations [negb], [andb] and [orb]. *)

(* ################################################################# *)
(** ** Propositional formulas *)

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

(** Unlike [bool], this type is _recursive_: the constructors [Not],
    [And] and [Or] take formulas as arguments. Elements of [form] are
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
    wet". A particular day's weather is a valuation: say [v p_0 = true]
    and [v p_1 = true] for a rainy day with a wet ground. The formula
    [Or (Not (Atom 0)) (Atom 1)] encodes [~ p_0 \/ p_1], that is "it is
    not raining, or the ground is wet"; with [v] as above, we expect
    the formula to evaluate to [true].

    The truth value of a formula under a valuation is computed by
    recursion on the formula's structure: at an atom, we look up its
    value; at a connective, we apply the corresponding boolean
    operation to the values of the subformulas. A recursive function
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

    To try the definition, we set up two valuations. [v_rainy] returns
    [true] for [p_0] (raining) and for [p_1] (wet), and [false] for
    every other atom. [v_dry] returns [false] for [p_0] and [true] for
    [p_1] (a wet ground on a dry day, perhaps after a wash). *)

Definition v_rainy : valuation :=
  fun x => orb (Nat.eqb x 0) (Nat.eqb x 1).
Definition v_dry : valuation :=
  fun x => Nat.eqb x 1.

Compute eval v_rainy (Or (Not (Atom 0)) (Atom 1)).
Compute eval v_dry   (Or (Not (Atom 0)) (Atom 1)).

(** Both print [true]. The first holds because [p_1] holds; the second
    holds because [~ p_0] does. A valuation making neither disjunct
    true would refute the formula. *)

(** **** Exercise: 1 star, standard (eval_example)

    Write the formula [(p_0 /\ p_1) \/ ~ p_2] as a term [ex_form] of
    type [form]. Compute its value under [v_rainy] and under a
    valuation of your choice that refutes it. *)

Definition ex_form : form.
Admitted.

Compute eval v_rainy ex_form.
Compute eval (fun x => Nat.eqb x 2) ex_form.
(** [] *)

(** **** Exercise: 1 star, standard (Imp)

    Define [Imp p q] to stand for the implication "[p] implies [q]",
    using [Not] and [Or]. Compute the value of [Imp (Atom 0) (Atom 1)]
    under a valuation where [p_0] holds and [p_1] does not. *)

Definition Imp (p q : form) : form.
Admitted.

Compute eval (fun x => Nat.eqb x 0) (Imp (Atom 0) (Atom 1)).
(** [] *)

(** **** Exercise: 2 stars, standard (size)

    Define [size], which counts the number of constructors in a
    formula. Compute the size of the formula
    [~ (p_0 /\ (p_1 \/ ~ p_2))]. *)

Definition size (p : form) : nat.
Admitted.

Compute size (Not (And (Atom 0) (Or (Atom 1) (Not (Atom 2))))).
(** [] *)

(* ################################################################# *)
(** ** Logical equivalence *)

(** Two formulas are _logically equivalent_ when they agree under
    every valuation, that is, under every function of type
    [nat -> bool]. A proposition states this directly, so we use one.
    (A boolean test also exists, since only the finitely many atoms of
    the two formulas matter, but writing it means building truth
    tables.) *)

Definition equiv (p q : form) : Prop :=
  forall v : valuation, eval v p = eval v q.

(** To prove that two formulas are equivalent, we take an arbitrary
    valuation [v] and show that the two sides evaluate to the same
    boolean under [v]. *)

(** *** Double negation *)

(** The first equivalence is [~ ~ p] equivalent to [p]. *)

Theorem double_negation (p : form) :
  equiv (Not (Not p)) p.
Proof.
  intros v. simpl.
  destruct (eval v p); reflexivity.
Qed.

(** [intros v] introduces the valuation and unfolds [equiv], and
    [simpl] computes what it can: the goal becomes
    [negb (negb (eval v p)) = eval v p]. We cannot compute [eval v p]
    any further, since [p] and [v] are unknown, but it is a boolean,
    so [destruct (eval v p)] splits on its two possible values. Each
    case holds by computation, and [reflexivity] closes both. *)

(** *** De Morgan *)

(** The first De Morgan law needs a split on two such values. *)

Theorem de_morgan_and (p q : form) :
  equiv (Not (And p q)) (Or (Not p) (Not q)).
Proof.
  intros v. simpl.
  destruct (eval v p); destruct (eval v q); reflexivity.
Qed.

(** Four cases remain after the two splits, one for each pair of truth
    values; [reflexivity] closes each of them by computation. *)

(** A wrong equivalence cannot be proved, and Rocq says so. The
    formulas [p /\ q] and [p \/ q] are not equivalent: after the two
    case splits, the second goal (where [p] is true and [q] is false)
    compares [true && false] with [true || false]. [Fail] expects the
    error, and [Abort.] discards the attempt. *)

Example wrong_equiv (p q : form) : equiv (And p q) (Or p q).
Proof.
  intros v. simpl.
  destruct (eval v p); destruct (eval v q).
  - reflexivity.
  - Fail reflexivity.
    (* Rocq reports: Unable to unify "(true || false)%bool" with
       "(true && false)%bool". *)
Abort.

(** **** Exercise: 1 star, standard (de_morgan_or)

    State and prove the second De Morgan law, [~ (p \/ q)] equivalent
    to [~ p /\ ~ q]. *)

Theorem de_morgan_or (p q : form) :
  equiv (Not (Or p q)) (And (Not p) (Not q)).
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** **** Exercise: 1 star, standard (idempotence)

    State and prove idempotence: [p /\ p] equivalent to [p], and
    [p \/ p] equivalent to [p]. *)

Theorem and_idem (p : form) : equiv (And p p) p.
Proof.
  (* FILL IN HERE *)
Admitted.

Theorem or_idem (p : form) : equiv (Or p p) p.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** **** Exercise: 1 star, standard (absorption)

    State and prove absorption: [p /\ (p \/ q)] equivalent to [p], and
    [p \/ (p /\ q)] equivalent to [p]. *)

Theorem and_absorb (p q : form) : equiv (And p (Or p q)) p.
Proof.
  (* FILL IN HERE *)
Admitted.

Theorem or_absorb (p q : form) : equiv (Or p (And p q)) p.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** **** Exercise: 2 stars, standard (distributivity)

    State and prove distributivity: [p /\ (q \/ r)] equivalent to
    [(p /\ q) \/ (p /\ r)]. *)

Theorem and_or_distr (p q r : form) :
  equiv (And p (Or q r)) (Or (And p q) (And p r)).
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** *** Properties of [equiv] *)

(** [equiv] is reflexive, symmetric and transitive. The proof of
    transitivity uses the two hypotheses as rewriting rules. *)

Theorem equiv_trans (p q r : form) :
  equiv p q -> equiv q r -> equiv p r.
Proof.
  intros Hpq Hqr v.
  rewrite Hpq.
  exact (Hqr v).
Qed.

(** [Hpq] has type [forall v, eval v p = eval v q]. [rewrite Hpq]
    finds an instance of the left side in the goal
    [eval v p = eval v r] and rewrites it; the goal becomes
    [eval v q = eval v r], which is [Hqr] applied to [v]. *)

(** **** Exercise: 1 star, standard (equiv_refl_sym)

    Prove that [equiv] is reflexive and symmetric. *)

Theorem equiv_refl (p : form) : equiv p p.
Proof.
  (* FILL IN HERE *)
Admitted.

Theorem equiv_sym (p q : form) : equiv p q -> equiv q p.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** **** Exercise: 2 stars, standard (equiv_congruence)

    Prove that [equiv] is a congruence for each connective: if
    [equiv p p'] and [equiv q q'], then [equiv (Not p) (Not p')],
    [equiv (And p q) (And p' q')] and [equiv (Or p q) (Or p' q')]. *)

Theorem equiv_not (p p' : form) : equiv p p' -> equiv (Not p) (Not p').
Proof.
  (* FILL IN HERE *)
Admitted.

Theorem equiv_and (p p' q q' : form) :
  equiv p p' -> equiv q q' -> equiv (And p q) (And p' q').
Proof.
  (* FILL IN HERE *)
Admitted.

Theorem equiv_or (p p' q q' : form) :
  equiv p p' -> equiv q q' -> equiv (Or p q) (Or p' q').
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(* ################################################################# *)
(** ** Negation normal form *)

(** A formula is in _negation normal form_ when every [Not] is applied
    directly to an atom. For example, [~ p_0 \/ (p_1 /\ ~ p_2)] is in
    negation normal form, but [~ (p_0 /\ p_1)] is not: its [Not] sits
    on a conjunction. *)

(** *** Checking the property *)

(** Being in negation normal form is a decidable property, checked by
    a boolean function. Patterns in a [match] may be nested and are
    tried in order; two branches with the same right-hand side may be
    joined with [|]. *)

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

(** *** Producing a formula in normal form *)

(** A function [nnf] should translate every formula to an equivalent
    one in negation normal form. Its direct definition would apply the
    De Morgan laws: the translation of [Not (And p q)] is the
    disjunction of the translations of [Not p] and [Not q]. Rocq
    rejects this, since the recursive call is on [Not p], which is not
    a subterm of [Not (And p q)]. The way around this is to translate
    a formula together with a _polarity_ [b], a boolean that records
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

(** *** Worked examples *)

(** We run the algorithm by hand on two formulas and check each result
    with Rocq. First, [nnf (~ (p_0 /\ ~ p_1))]:
[[
    nnf_pol true  (~ (p_0 /\ ~ p_1))
  = nnf_pol false (p_0 /\ ~ p_1)
  = nnf_pol false p_0 \/ nnf_pol false (~ p_1)
  = ~ p_0 \/ nnf_pol true p_1
  = ~ p_0 \/ p_1
]]
    And in Rocq: *)

Example nnf_ex1 :
  nnf (Not (And (Atom 0) (Not (Atom 1))))
  = Or (Not (Atom 0)) (Atom 1).
Proof. reflexivity. Qed.

(** [reflexivity] closes the goal, since Rocq evaluates both sides to
    the same formula.

    A longer example, [nnf (~ ~ (p_0 \/ ~ p_1))]: the two negations
    cancel, and the polarity returns to [true]. The result is
    [p_0 \/ ~ p_1], left unchanged. *)

Example nnf_ex2 :
  nnf (Not (Not (Or (Atom 0) (Not (Atom 1)))))
  = Or (Atom 0) (Not (Atom 1)).
Proof. reflexivity. Qed.

(** [Compute] shows the normal form of a larger formula, and [is_nnf]
    confirms that it is in negation normal form. *)

Compute nnf (Not (And (Atom 0) (Not (Or (Atom 1) (Atom 2))))).

Example nnf_example_is_nnf :
  is_nnf (nnf (Not (And (Atom 0) (Not (Or (Atom 1) (Atom 2)))))) = true.
Proof. reflexivity. Qed.

(** **** Exercise: 1 star, standard (nnf_by_hand)

    Compute [nnf (Not (Or (And (Atom 0) (Atom 1)) (Not (Atom 2))))] by
    hand, then check your answer with [Compute]. *)

Compute nnf (Not (Or (And (Atom 0) (Atom 1)) (Not (Atom 2)))).

Definition nnf_by_hand_answer : form.
Admitted.

Example nnf_by_hand :
  nnf (Not (Or (And (Atom 0) (Atom 1)) (Not (Atom 2))))
  = nnf_by_hand_answer.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** Two properties of [nnf] are wanted: [is_nnf (nnf p) = true],
    saying that the output is always in negation normal form, and
    [equiv (nnf p) p], saying that the output is equivalent to the
    input. Unlike the equivalences above, whose proofs treat
    [eval v p] as an unknown boolean, these are claims about a
    function that recurses on [p], and case analysis does not prove
    them:
    [destruct p] leaves goals about the unknown subformulas of [p], and
    there is no induction hypothesis to call upon. They need
    _structural induction_ on [p], the subject of the next chapter. *)

(** A reference card for the tactics used so far, all from [basics.v]:
    - [reflexivity]: close [x = y] when both sides compute to the same
      value.
    - [unfold f], [simpl]: unfold a definition, or simplify by
      computation.
    - [intros x H]: move variables and premises into the context; here
      [intros v] also unfolds [equiv] to expose its [forall].
    - [rewrite L] / [rewrite <- L]: rewrite with an equation [L].
    - [destruct e]: split on the constructors of [e]; [t1; t2] runs [t2]
      on every goal [t1] produces.
    - [exact H], [discriminate H]: close a goal with a hypothesis, or
      from an equation between distinct constructors.

    New in this chapter: [Inductive] with arguments ([form]), [Fixpoint]
    ([eval], [size], [is_nnf], [nnf_pol]) and nested patterns in
    [match]. *)

(** The next chapter, [induction.v], proves the two properties of
    [nnf] left open above, by structural induction. *)

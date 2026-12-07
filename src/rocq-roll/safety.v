(** * Safety: Progress, Preservation and Type Safety *)

(** Student copy. Each exercise below is unfinished: replace
    [(* FILL IN HERE *)] and [Admitted.] by your own proof ending in
    [Qed.]. Worked examples and explanations are unchanged. *)

(** A closed term is _stuck_ if it is not a value and cannot take a step.
    For example, [App Tru Fls] applies a boolean as if it were a function,
    and no rule lets it step. Stuck terms are run-time errors. This chapter
    proves that a well-typed closed term never reaches a stuck term, by way
    of two theorems.

    - _Progress_: a closed well-typed term is a value or can take a step.
    - _Preservation_: if a closed term of type [T] takes a step, the result
      also has type [T].

    Along a multistep reduction, preservation keeps every term well typed, and
    progress then says that none of them is stuck. The proofs follow the
    [StlcProp] chapter of _Programming Language Foundations_. This file
    imports the chapter [Stlc]. *)

From stdpp Require Import strings gmap relations.
From RR Require Import stlc.

(* ################################################################# *)
(** ** Canonical forms *)

(** The type of a closed value determines its form. A value of type
    [Bool] is [Tru] or [Fls], and a value of function type is an
    abstraction. *)

Lemma canonical_bool t :
  has_type ∅ t Bool -> value t -> t = Tru \/ t = Fls.
Proof.
  intros Ht Hv.
  destruct Hv as [x T u | | ].
  - inversion Ht.
  - left.
    reflexivity.
  - right.
    reflexivity.
Qed.

(** [destruct Hv as [x T u | | ]] does case analysis on the derivation of
    [value t], one case per constructor of [value]. It also replaces [t]
    by the corresponding value in [Ht]. In the first case [Ht] claims
    that an abstraction has type [Bool]; no typing rule concludes that, so
    [inversion Ht] closes the goal. The other two cases choose a side of
    the disjunction with [left] or [right], as in [bool_cases] of the
    chapter [Induction].

    The lemma for function types has the same structure. Here [inversion]
    closes the two boolean cases and, in the abstraction case, gives the
    equation [T = T1], which [subst] uses to replace [T]. The tactic
    [exists x, u] supplies the witnesses. *)

Lemma canonical_arrow t T1 T2 :
  has_type ∅ t (Arrow T1 T2) -> value t ->
  exists x u, t = Abs x T1 u.
Proof.
  intros Ht Hv.
  destruct Hv as [x T u | | ]; inversion Ht; subst.
  exists x, u.
  reflexivity.
Qed.

(* ################################################################# *)
(** ** Progress *)

(** The proof of progress is by induction on the typing derivation. The
    derivation has context [∅], but its sub-derivations have other
    contexts (the premise of [T_Abs] has a larger one), so the induction
    hypotheses must hold for an arbitrary context. A plain [induction Ht]
    cannot be used on a derivation whose context is the constant [∅]: the
    index must be a variable. So the proof replaces [∅] by a variable [Γ]
    with an equation [E : Γ = ∅], using [remember ∅ as Γ eqn:E], then
    moves [E] into the goal with [revert E] so that every induction
    hypothesis has the premise [Γ = ∅], and then runs
    [induction Ht as [...]]. Each case may use [E]. The pattern names
    the six cases in the order of the typing rules; [_] discards a
    hypothesis that the case does not need.

    - [T_Var]: a variable has no type in the empty context, so this case
      is impossible. Rewriting with [E] and stdpp's [lookup_empty] turns
      the lookup hypothesis into [None = Some T], and [discriminate]
      closes the goal.
    - [T_Abs], [T_Tru], [T_Fls]: the term is a value.
    - [T_App]: an application [App t1 t2] always steps. Each induction
      hypothesis says that a subterm is a value or steps. If [t1] steps,
      rule [ST_App1] applies; if [t1] is a value and [t2] steps, [ST_App2]
      applies; if both are values, [t1] is an abstraction by
      [canonical_arrow], and [ST_AppAbs] applies. The induction hypotheses
      have the premise [∅ = ∅], supplied by [eq_refl]. The pattern
      [[Hv1 | [t1' Hs1]]] after [destruct ... as] splits the disjunction
      and, in the second case, unpacks the existential into its witness
      and its proof.
    - [T_If]: like the case for application, with [canonical_bool] in
      place of [canonical_arrow]. *)

(** Observe and Infer:

    Step through the first lines of [progress] below, up to and
    including [induction Ht as [...]; intros E].

    - After [remember ∅ as Γ eqn:E.], what has replaced [∅] in the
      hypothesis [Ht], and what new hypothesis appeared?
    - After [induction Ht ...], how many goals are there, and which typing
      rule does each one come from? *)

(** **** Exercise: 2 stars, standard (progress_if)

    Prove [progress], following the plan above. The notes give the proof
    script for [T_Var], [T_Abs] and [T_App] and describe [T_Tru] and
    [T_Fls] in one sentence; [T_If] is the exercise. *)

Theorem progress t T :
  has_type ∅ t T -> value t \/ exists t', step t t'.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** **** Exercise: 2 stars, standard (three_steps)

    Give a closed, well-typed term of type [Bool] that takes at least
    three steps to reach the value [Tru]. Prove that it has type [Bool],
    and exhibit the step sequence by hand as a proof of [multistep], with
    one [rtc_l] per step as in [multistep_notB]. *)

Definition three_steps : tm.
Admitted.

Example three_steps_typed : has_type ∅ three_steps Bool.
Proof.
  (* FILL IN HERE *)
Admitted.

Example three_steps_reduces : multistep three_steps Tru.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** **** Exercise: 2 stars, standard (progress_bool)

    Prove that a closed well-typed term of type [Bool] is [Tru], is
    [Fls], or takes a step. Derive it from [progress] and
    [canonical_bool]. *)

Lemma progress_bool t :
  has_type ∅ t Bool -> t = Tru \/ t = Fls \/ exists t', step t t'.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(* ################################################################# *)
(** ** Preservation *)

(** The step that needs work is [ST_AppAbs], which replaces
    [App (Abs x T1 t) v] by [subst x v t]. The body [t] is typed in the
    context [<[x := T1]> ∅] and the argument [v] in [∅]; we need that
    substituting [v] for [x] gives a term typed in [∅]. The proof of this
    substitution lemma passes under binders, where the context grows, so
    it must be stated for an arbitrary context [Γ]. It also places [v],
    typed in the empty context, at a position typed in [Γ]. This needs
    weakening. *)

(* ================================================================= *)
(** *** Weakening *)

(** A term typed in a context remains typed in any larger context. In
    stdpp, [Γ ⊆ Γ'] says that every binding of [Γ] is in [Γ']. *)

Lemma weakening Γ Γ' t T :
  Γ ⊆ Γ' -> has_type Γ t T -> has_type Γ' t T.
Proof.
  intros Hsub Ht.
  revert Γ' Hsub.
  induction Ht as
    [Γ x T Hx | Γ x T1 T2 t _ IH | Γ t1 t2 T1 T2 _ IH1 _ IH2
    | Γ | Γ | Γ t1 t2 t3 T _ IH1 _ IH2 _ IH3]; intros Γ' Hsub.
  - apply T_Var.
    exact (lookup_weaken _ _ _ _ Hx Hsub).
  - apply T_Abs.
    apply IH.
    apply insert_mono.
    exact Hsub.
  - apply T_App with (T1 := T1).
    + apply IH1.
      exact Hsub.
    + apply IH2.
      exact Hsub.
  - apply T_Tru.
  - apply T_Fls.
  - apply T_If.
    + apply IH1.
      exact Hsub.
    + apply IH2.
      exact Hsub.
    + apply IH3.
      exact Hsub.
Qed.

(** As in [eval_nnf_pol] in the chapter [Induction], the larger context
    [Γ'] is moved back into the goal with [revert] before the induction:
    in the [T_Abs] case the induction hypothesis is used with
    [<[x := T1]> Γ']. The stdpp lemmas [lookup_weaken] and [insert_mono]
    say that lookup and insertion respect [⊆].

    Since the empty map is contained in every map
    ([map_empty_subseteq]), a closed term typed in the empty context is
    typed in every context. *)

Lemma weakening_empty Γ t T : has_type ∅ t T -> has_type Γ t T.
Proof.
  intros H.
  apply (weakening ∅ Γ t T).
  - apply map_empty_subseteq.
  - exact H.
Qed.

(* ================================================================= *)
(** *** The substitution lemma *)

(** The proof is by induction on the term [t], generalising [Γ] and [T],
    with [inversion] on the typing derivation in each case. The two cases
    that involve variables split on whether the variable is [x]. The
    stdpp lemmas [bool_decide_eq_true] and [bool_decide_eq_false] relate
    the test [bool_decide (x = y)] to the proposition [x = y]: we split on
    the test with [destruct], and in the case where it is [true] the
    first lemma gives [x = y], while in the case where it is [false] the
    second gives [x <> y].

    - [t = Var y]. If [y = x], the hypothesis gives [T = U] and the term
      becomes [v], typed by [weakening_empty]. Otherwise the term is
      unchanged and its type is looked up past the binding of [x]
      ([lookup_insert_ne]).
    - [t = Abs y S t1]. If [y = x], substitution stops, and the inner
      binding of [x] hides the outer one: [insert_insert_eq] states
      [<[x := S]> (<[x := U]> Γ) = <[x := S]> Γ]. Otherwise the two
      bindings commute ([insert_insert_ne]), and the induction hypothesis
      applies with context [<[y := S]> Γ].

    In the variable case, [injection Hy as E] takes apart the equation
    [Some U = Some T] and gives [E : U = T]. *)

Lemma subst_preserves_typing Γ x U t v T :
  has_type (<[x := U]> Γ) t T ->
  has_type ∅ v U ->
  has_type Γ (subst x v t) T.
Proof.
  intros Ht Hv.
  revert Γ T Ht.
  induction t as [y | t1 IH1 t2 IH2 | y S t1 IH | | | t1 IH1 t2 IH2 t3 IH3];
    intros Γ T Ht; simpl; inversion Ht as
      [Γ0 y0 T0 Hy | Γ0 y0 T1 T2 t0 Ht1 | Γ0 t0 t0' T1 T2 Ht1 Ht2
      | | | Γ0 t0 t0' t0'' T0 Ht1 Ht2 Ht3]; subst.
  - (* Var *)
    destruct (bool_decide (x = y)) eqn:Hb.
    + apply bool_decide_eq_true in Hb.
      subst y.
      rewrite lookup_insert_eq in Hy.
      injection Hy as E.
      subst.
      apply weakening_empty.
      exact Hv.
    + apply bool_decide_eq_false in Hb.
      apply T_Var.
      rewrite lookup_insert_ne in Hy by exact Hb.
      exact Hy.
  - (* App *)
    apply T_App with (T1 := T1).
    + exact (IH1 _ _ Ht1).
    + exact (IH2 _ _ Ht2).
  - (* Abs *)
    destruct (bool_decide (x = y)) eqn:Hb.
    + apply bool_decide_eq_true in Hb.
      subst y.
      apply T_Abs.
      rewrite insert_insert_eq in Ht1.
      exact Ht1.
    + apply bool_decide_eq_false in Hb.
      apply T_Abs.
      apply IH.
      rewrite insert_insert_ne by exact Hb.
      exact Ht1.
  - (* Tru *)
    apply T_Tru.
  - (* Fls *)
    apply T_Fls.
  - (* If *)
    apply T_If.
    + exact (IH1 _ _ Ht1).
    + exact (IH2 _ _ Ht2).
    + exact (IH3 _ _ Ht3).
Qed.

(* ================================================================= *)
(** *** Preservation *)

(** The proof is by induction on the typing derivation, with the context
    remembered as in [progress] and with [t'] generalised, followed by
    [inversion] on the step. Each congruence rule ([ST_App1], [ST_App2],
    [ST_If]) is handled by an induction hypothesis, [ST_IfTru] and
    [ST_IfFls] by the typing of the branches, and [ST_AppAbs] by
    inverting the typing of the abstraction and applying the substitution
    lemma. *)

Theorem preservation t t' T :
  has_type ∅ t T -> step t t' -> has_type ∅ t' T.
Proof.
  intros Ht.
  remember ∅ as Γ eqn:E.
  revert t' E.
  induction Ht as
    [Γ x T _ | Γ x T1 T2 t _ _ | Γ t1 t2 T1 T2 Ht1 IH1 Ht2 IH2
    | Γ | Γ | Γ t1 t2 t3 T Ht1 IH1 Ht2 _ Ht3 _]; intros t' E Hs;
    inversion Hs as
      [ xa Ta ta va Hva | a1 a1' a2 Hsa | b1 b2 b2' Hvb Hsb | | 
      | c1 c1' c2 c3 Hsc ]; subst.
  - (* ST_AppAbs *)
    inversion Ht1 as [| ? ? ? ? ? Hb | | | |]; subst.
    exact (subst_preserves_typing _ _ _ _ _ _ Hb Ht2).
  - (* ST_App1 *)
    apply T_App with (T1 := T1).
    + apply IH1.
      * reflexivity.
      * exact Hsa.
    + exact Ht2.
  - (* ST_App2 *)
    apply T_App with (T1 := T1).
    + exact Ht1.
    + apply IH2.
      * reflexivity.
      * exact Hsb.
  - (* ST_IfTru *)
    exact Ht2.
  - (* ST_IfFls *)
    exact Ht3.
  - (* ST_If *)
    apply T_If.
    + apply IH1.
      * reflexivity.
      * exact Hsc.
    + exact Ht2.
    + exact Ht3.
Qed.

(* ################################################################# *)
(** ** Type safety *)

(** [stuck] is the definition from the start of this chapter. Type
    safety says that no multistep reduction from a closed well-typed term
    reaches a stuck term. *)

Definition stuck (t : tm) : Prop :=
  ~ value t /\ ~ exists t', step t t'.

Theorem type_safety t t' T :
  has_type ∅ t T -> multistep t t' -> ~ stuck t'.
Proof.
  intros Ht Hs.
  revert Ht.
  induction Hs as [t | t1 t2 t3 Hs12 _ IH]; intros Ht.
  - intros [Hnv Hns].
    destruct (progress t T Ht) as [Hv | Hst].
    + apply Hnv.
      exact Hv.
    + apply Hns.
      exact Hst.
  - apply IH.
    exact (preservation _ _ _ Ht Hs12).
Qed.

(** The proof is by induction on the multistep reduction. If it has no steps,
    [progress] contradicts stuckness. Otherwise [preservation] types the
    term after the first step, and the induction hypothesis handles the
    rest. The command [Print Assumptions type_safety] confirms that the
    proof uses no axioms. *)

Print Assumptions type_safety.

(** Two small worked examples prepare for the exercise below. The first
    inverts a multistep reduction of a value: the reduction either
    has no steps, or it has a first step, which [value_no_step] rules
    out ([exfalso] changes the goal to [False] so that we may derive that
    contradiction). The second uses [assert (E : T) by tac] to
    state a helper fact, here an equation obtained from
    [step_deterministic], before using it. *)

Example value_multistep_self v v' : value v -> multistep v v' -> v = v'.
Proof.
  intros Hv H.
  inversion H as [| ? t' ? Hs _]; subst.
  - reflexivity.
  - exfalso.
    apply (value_no_step _ Hv).
    exists t'.
    exact Hs.
Qed.

Example step_twice_same t t1 t2 :
  step t t1 -> step t t2 -> t1 = t2 /\ t2 = t1.
Proof.
  intros H1 H2.
  assert (E : t1 = t2) by exact (step_deterministic _ _ _ H1 H2).
  split.
  - exact E.
  - rewrite E.
    reflexivity.
Qed.

(** **** Exercise: 2 stars, standard (unique_values)

    Prove that every closed, well-typed term that reaches a value under
    [multistep] reaches a _unique_ value. First prove
    [multistep_value_unique] for an arbitrary term, by induction on the
    first multistep reduction, using [step_deterministic] and [value_no_step]. The proof of [multistep_value_unique] is given up to its last case; complete it. The theorem [unique_values] is then given. *)

Lemma multistep_value_unique t v1 v2 :
  multistep t v1 -> value v1 -> multistep t v2 -> value v2 -> v1 = v2.
Proof.
  intros H1.
  revert v2.
  induction H1 as [t | t1 t2 t3 Hs12 _ IH]; intros v2 Hv1 H2 Hv2.
  - (* no steps: t is a value, so it cannot step *)
    inversion H2 as [| ? t' ? Hs _]; subst.
    + reflexivity.
    + exfalso.
      apply (value_no_step _ Hv1).
      exists t'.
      exact Hs.
  - (* a first step t1 --> t2 *)
    (* FILL IN HERE *)
    admit.
Admitted.

Theorem unique_values t T v1 v2 :
  has_type ∅ t T ->
  multistep t v1 -> value v1 ->
  multistep t v2 -> value v2 ->
  v1 = v2.
Proof.
  intros _ H1 V1 H2 V2.
  exact (multistep_value_unique t v1 v2 H1 V1 H2 V2).
Qed.
(** [] *)

(** **** Exercise: 2 stars, standard (normalising)

    A closed term is _normalising_ if it reaches a value in finitely many
    steps. Give an example of each: a well-typed term that is normalising,
    and a term that has no type and is not normalising. The second never
    gets stuck, so never getting stuck does not imply normalising. For
    the first, prove that it is well typed and that it reaches a value. For the second, define it
    and explain in a comment, on paper, why it does not normalise and why
    it has no type. *)

Definition normalising : tm.
Admitted.

Example normalising_typed : has_type ∅ normalising Bool.
Proof.
  (* FILL IN HERE *)
Admitted.

Example normalising_reduces : multistep normalising Tru.
Proof.
  (* FILL IN HERE *)
Admitted.

Definition omega : tm.
Admitted.

(** FILL IN HERE *)
(** [] *)

(** **** Going further, optional (products)

    Extend the language with a product type. Add [Prod T1 T2] to [ty], a
    pair constructor [Pair t1 t2] and projections [Fst t] and [Snd t] to
    [tm], and step and typing rules for them. Re-check progress and
    preservation. Which existing lemmas need new cases, and which go
    through unchanged? This exercise changes the language, so do it in a
    copy of the chapters [Stlc] and [Safety]. This is optional reading, with no proof to write. *)

(** Sketch of an answer. A pair of values is a new value. The new step
    rules reduce the two components of a pair left to right, reduce
    [Fst (Pair v1 v2)] to [v1] and [Snd (Pair v1 v2)] to [v2], and
    reduce the argument of a projection. Every proof by induction or
    case analysis over types, terms, values, steps or typing derivations
    gets new cases: [subst], [free_in], [subst_not_free], [value_no_step],
    [step_deterministic], [arrow_neq], [type_uniqueness],
    [typed_not_free], [canonical_bool], [canonical_arrow], [progress],
    [weakening], [subst_preserves_typing] and [preservation]. Most new cases are
    congruences handled by the induction hypotheses. Progress needs a new
    canonical forms lemma: a closed value of type [Prod T1 T2] is a pair of
    values. Preservation for the projection steps inverts the typing of
    the pair. [weakening_empty], [type_safety] and [typed_closed] go
    through unchanged, since they only use the lemmas above. *)
(** [] *)

(** **** Going further, optional (nat)

    Extend the language with natural numbers: a type [Nat], terms [Zero],
    [Succ t], [Pred t] and [IsZero t], with step and typing rules of your
    choice. Prove progress and preservation for the extended language.
    As for products, work in a copy of the chapters [Stlc] and
    [Safety]. This is optional reading, with no proof to write. *)

(** Sketch of an answer. Take as values [Zero] and [Succ v] for a value
    [v] (the numerals), with steps [Pred Zero --> Zero],
    [Pred (Succ v) --> v], [IsZero Zero --> Tru], [IsZero (Succ v) -->
    Fls], and congruence rules under [Succ], [Pred] and [IsZero]. The
    typing rules give [Zero], [Succ t] and [Pred t] type [Nat] when [t]
    has type [Nat], and [IsZero t] type [Bool]. The same lemmas as for
    products get new cases. Progress needs a canonical forms lemma for
    [Nat]: a closed value of type [Nat] is [Zero] or [Succ v] with [v] a
    value. In [step_deterministic] the new cases use [value_no_step] to
    rule out a step inside [Succ v]. *)
(** [] *)

(** A reference card for the tactics new in this chapter:
    - [remember e as x eqn:E]: replace [e] by a fresh variable [x] and
      record [E : x = e], so that [induction] can run on a derivation
      whose index is the constant [e].
    - [induction H as [...]]: induction on a typing or multistep
      derivation [H]; the pattern has one part per rule.
    - [destruct H as [H1 | H2]]: split a disjunction hypothesis; with an
      existential, [destruct H as [x Hx]] unpacks it.
    - [left] / [right], [exists], [inversion], [subst]: as in the earlier
      chapters.
    - [exfalso]: change the goal to [False], to use a contradiction.

    The stdpp lemmas [bool_decide_eq_true] and [bool_decide_eq_false]
    turn a [bool_decide] test into a proposition, and the lemmas for
    finite maps ([lookup_insert_eq], [lookup_insert_ne],
    [insert_insert_eq], [insert_insert_ne], [lookup_weaken]) are used
    with [rewrite] and [exact]. *)

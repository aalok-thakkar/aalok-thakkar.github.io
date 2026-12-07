(** * Stlc: The Simply Typed Lambda Calculus *)

(** Student copy. Each exercise below is unfinished: replace
    [(* FILL IN HERE *)] and [Admitted.] by your own proof ending in
    [Qed.]. Worked examples and explanations are unchanged. *)

(** The simply typed lambda calculus is a small functional programming
    language built from two ingredients: booleans and functions. Every
    term has at most one type in a given context, assigned by a small set
    of inference rules, and a term runs one small step at a time. This
    chapter sets up the syntax, the semantics and the type system in Rocq.
    The chapter [Safety] ties them together with a machine-checked proof
    that well-typed programs do not go wrong.

    The definitions follow the [Stlc] chapter of _Programming Language
    Foundations_, Volume 2 of B. C. Pierce et al., _Software Foundations_,
    with typing contexts taken from stdpp. *)

From stdpp Require Import strings gmap relations.

(* ################################################################# *)
(** ** Syntax *)

(** On paper, types and terms are given by the grammars

[[
       T ::= Bool | T1 -> T2
       t ::= x | t1 t2 | \x:T. t | true | false | if t1 then t2 else t3
]]

    where [x] ranges over variables. A function [\x:T. t] names its
    argument [x] and gives its type [T]; [t1 t2] applies [t1] to [t2]. Each
    grammar becomes an inductive type with one constructor per
    alternative. *)

Inductive ty : Type :=
  | Bool
  | Arrow (T1 T2 : ty).

Inductive tm : Type :=
  | Var (x : string)
  | App (t1 t2 : tm)
  | Abs (x : string) (T : ty) (t : tm)
  | Tru
  | Fls
  | If (t1 t2 t3 : tm).

(** Variables are strings. Some example terms: the identity and negation
    on booleans, and a function that applies its argument twice. *)

Definition idB : tm := Abs "x" Bool (Var "x").
Definition notB : tm := Abs "x" Bool (If (Var "x") Fls Tru).
Definition twice : tm :=
  Abs "f" (Arrow Bool Bool)
    (Abs "x" Bool (App (Var "f") (App (Var "f") (Var "x")))).

(** Software Foundations adds notation so that terms can be written as on
    paper; we keep the constructors visible. *)

(* ################################################################# *)
(** ** Substitution *)

(** Applying [\x:T. t] to an argument [s] replaces [x] by [s] in [t]. We
    write [[x := s] t] for the result of this substitution, defined by
    recursion on [t]. *)

Fixpoint subst (x : string) (s : tm) (t : tm) : tm :=
  match t with
  | Var y => if bool_decide (x = y) then s else Var y
  | App t1 t2 => App (subst x s t1) (subst x s t2)
  | Abs y T t1 =>
      if bool_decide (x = y) then Abs y T t1
      else Abs y T (subst x s t1)
  | Tru => Tru
  | Fls => Fls
  | If t1 t2 t3 =>
      If (subst x s t1) (subst x s t2) (subst x s t3)
  end.

(** [bool_decide (x = y)] is stdpp's boolean test for the proposition
    [x = y]; it is available for any proposition that stdpp knows how to
    decide, such as equality of strings. Rocq's [if] needs a boolean
    condition, so we use [bool_decide] rather than stdpp's [decide].
    The variable and binder cases do more than recurse.

    - A variable is replaced only if it is [x].
    - Under a binder for [x], the inner [x] refers to the new binding, so
      substitution stops. The following prints
      [App Tru (Abs "x" Bool (Var "x"))]. *)

Compute subst "x" Tru (App (Var "x") (Abs "x" Bool (Var "x"))).

(** An occurrence of a variable [y] in a term is _free_ if it is not
    inside a binder [\y], and a term is _closed_ if it has no free
    variables. This definition of substitution is correct when [s] is
    closed. Otherwise substituting under a binder [\y] could capture a
    free [y] of [s]. A step from a closed term (defined below)
    substitutes only a closed value and gives a closed term again, so
    this is enough here. *)

(** **** Exercise: 1 star, standard (subst_by_hand)

    Compute by hand the result of [subst "x" Fls (App (Var "x") (Var "y"))]
    and of [subst "x" Tru (Abs "y" Bool (App (Var "x") (Var "y")))], then
    check your answers with [Compute]. *)

Compute subst "x" Fls (App (Var "x") (Var "y")).
Compute subst "x" Tru (Abs "y" Bool (App (Var "x") (Var "y"))).

Definition subst_by_hand_1_answer : tm.
Admitted.

Example subst_by_hand_1 :
  subst "x" Fls (App (Var "x") (Var "y")) = subst_by_hand_1_answer.
Proof.
  (* FILL IN HERE *)
Admitted.

Definition subst_by_hand_2_answer : tm.
Admitted.

Example subst_by_hand_2 :
  subst "x" Tru (Abs "y" Bool (App (Var "x") (Var "y")))
  = subst_by_hand_2_answer.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** *** Induction on terms *)

(** The type [tm] has six constructors, three of them recursive. So
    [induction t] produces six cases, one per constructor, and in each
    recursive case an induction hypothesis for each immediate subterm.
    The pattern after [as] lists, constructor by constructor, the names
    of the new variables and hypotheses; [|] separates constructors. *)

(** Observe and Infer:

    Step through [subst_self], which says that replacing [x] by [x]
    itself changes nothing.

    - After [induction t as [...]; simpl], how many goals are there, and
      which have an induction hypothesis in the context?
    - In the [Var] case, what does [destruct ... eqn:Hb] add to the
      context that a plain [destruct] does not? *)

Lemma subst_self x t : subst x (Var x) t = t.
Proof.
  induction t
    as [y | t1 IH1 t2 IH2 | y T t1 IH | |
        | t1 IH1 t2 IH2 t3 IH3];
    simpl.
  - destruct (bool_decide (x = y)) eqn:Hb.
    + apply bool_decide_eq_true in Hb.
      rewrite Hb.
      reflexivity.
    + reflexivity.
  - rewrite IH1.
    rewrite IH2.
    reflexivity.
  - destruct (bool_decide (x = y)).
    + reflexivity.
    + rewrite IH.
      reflexivity.
  - reflexivity.
  - reflexivity.
  - rewrite IH1.
    rewrite IH2.
    rewrite IH3.
    reflexivity.
Qed.

(** The variable cases split on the test [bool_decide (x = y)], and the
    other cases rewrite with the induction hypotheses, as in
    [add_0_r_example] of the chapter [Induction]. The form
    [destruct e eqn:Hb] also records the outcome of the split as a
    hypothesis, here [Hb : bool_decide (x = y) = true] in the first
    case. The stdpp lemma [bool_decide_eq_true] turns it into
    [x = y], and [rewrite Hb] replaces [x] by [y] in the goal. *)

(** **** Exercise: 2 stars, standard (free_in)

    Define [free_in x t], which returns [true] when [x] occurs free in
    [t]. Then compute [free_in "x" idB], [free_in "x" notB] and
    [free_in "x" (Abs "y" Bool (Var "x"))]. *)

Definition free_in (x : string) (t : tm) : bool.
Admitted.

Compute free_in "x" idB.
Compute free_in "x" notB.
Compute free_in "x" (Abs "y" Bool (Var "x")).

Example test_free_in_1 : free_in "x" idB = false.
Proof.
  (* FILL IN HERE *)
Admitted.

Example test_free_in_2 : free_in "x" notB = false.
Proof.
  (* FILL IN HERE *)
Admitted.

Example test_free_in_3 : free_in "x" (Abs "y" Bool (Var "x")) = true.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** **** Exercise: 2 stars, standard (subst_not_free)

    Prove that substituting for a variable that does not occur free leaves
    the term unchanged. Use structural induction on [t]. *)

Lemma subst_not_free x s t :
  free_in x t = false -> subst x s t = t.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(* ################################################################# *)
(** ** Small-step semantics *)

(** The _values_ are the terms that are final results: functions and the
    two booleans. *)

Inductive value : tm -> Prop :=
  | v_abs x T t : value (Abs x T t)
  | v_tru : value Tru
  | v_fls : value Fls.

(** A term [t] _steps_ to [t'], written [t --> t'], according to the rules
    below. Arguments are reduced to values before the call (call by
    value), left to right, and an [if] reduces its condition first.

[[
                  v value
     ---------------------------------  (app-abs)
       (\x:T. t) v --> [x := v] t

            t1 --> t1'
     ------------------------  (app1)
       t1 t2 --> t1' t2

       v1 value    t2 --> t2'
     --------------------------  (app2)
         v1 t2 --> v1 t2'

     -----------------------------------  (if-true)
       if true then t2 else t3 --> t2

     ------------------------------------  (if-false)
       if false then t2 else t3 --> t3

                      t1 --> t1'
     ---------------------------------------------------  (if)
       if t1 then t2 else t3 --> if t1' then t2 else t3
]]

    As with [lit] and [clause] in the chapter [Induction], each rule
    becomes a constructor of an inductive proposition, named after the
    rule: [ST_AppAbs] for app-abs, [ST_IfTru] for if-true, and so on. *)

Inductive step : tm -> tm -> Prop :=
  | ST_AppAbs x T t v :
      value v -> step (App (Abs x T t) v) (subst x v t)
  | ST_App1 t1 t1' t2 :
      step t1 t1' -> step (App t1 t2) (App t1' t2)
  | ST_App2 v1 t2 t2' :
      value v1 -> step t2 t2' -> step (App v1 t2) (App v1 t2')
  | ST_IfTru t2 t3 : step (If Tru t2 t3) t2
  | ST_IfFls t2 t3 : step (If Fls t2 t3) t3
  | ST_If t1 t1' t2 t3 :
      step t1 t1' -> step (If t1 t2 t3) (If t1' t2 t3).

(** A _multistep reduction_ is a sequence of zero or more steps. stdpp provides the
    reflexive-transitive closure [rtc R] of any relation [R], with
    constructors [rtc_refl : rtc R x x] and
    [rtc_l : R x y -> rtc R y z -> rtc R x z]. *)

Definition multistep : tm -> tm -> Prop := rtc step.

Example multistep_notB : multistep (App notB Tru) Fls.
Proof.
  eapply rtc_l.
  { apply ST_AppAbs. exact v_tru. }
  eapply rtc_l.
  { exact (ST_IfTru Fls Tru). }
  apply rtc_refl.
Qed.

(** The tactic [eapply rtc_l] is [apply] that is allowed to leave a
    variable open. Here the intermediate term (which is
    [If Tru Fls Tru]) is not named in the proof; Rocq fills it in when
    the first goal, the single step, is solved. [eapply] leaves two
    goals, the first step and the rest of the reduction; the braces
    focus on the first. Finally [apply rtc_refl] closes the empty
    reduction [rtc step x x]. *)

(** **** Exercise: 2 stars, standard (twice_notB_Tru)

    Write out the multistep reduction of [App twice notB] applied to [Tru]
    to a value, step by step. Check your answer with a Rocq proof. *)

(** FILL IN HERE *)

Example twice_notB_Tru : multistep (App (App twice notB) Tru) Tru.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** *** Inversion on step derivations *)

(** The tactic [inversion], met in the chapter [Induction], also
    reasons about [step]: a hypothesis [H : step t t'] can only have
    been built by a rule whose conclusion matches [t] and [t'], and
    [inversion H] produces one goal per such rule. When no rule
    matches, no goals remain. For example, [Tru] does not step. *)

Example tru_no_step t' : ~ step Tru t'.
Proof.
  intros H.
  inversion H.
Qed.

(** Here is a second example of the same shape: a function [Abs x T t]
    does not step either, since no rule has it as the left-hand side. *)

Example abs_no_step x T t t' : ~ step (Abs x T t) t'.
Proof.
  intros H.
  inversion H.
Qed.

(** Inverting the wrong hypothesis does not help. In the next claim
    both [Hv : value v] and [Hs : step v Tru] are available, but
    [inversion Hv] only splits on the three forms of value. It leaves
    the goal [False] three times, with [Hs] untouched, and nothing
    closes them. The remaining case needs [inversion Hs] as well. *)

Example wrong_inversion (v : tm) : value v -> ~ step v Tru.
Proof.
  intros Hv Hs.
  inversion Hv.
  Fail reflexivity.
  (* Rocq reports: Cannot find a relation to rewrite. *)
Abort.

(** The tactic [destruct] also splits a derivation: [destruct Hv] for
    [Hv : value v] gives one case per constructor of [value], with [v]
    replaced by the matching term. Here is a lemma that lists the
    forms of a value. [exists x, T, t] supplies three witnesses at
    once. *)

Example value_cases v :
  value v -> (exists x T t, v = Abs x T t) \/ v = Tru \/ v = Fls.
Proof.
  intros Hv.
  destruct Hv as [x T t | | ].
  - left.
    exists x, T, t.
    reflexivity.
  - right.
    left.
    reflexivity.
  - right.
    right.
    reflexivity.
Qed.

(** **** Exercise: 2 stars, standard (value_no_step)

    Prove that a value does not step. Use case analysis on [value v] and
    on any purported step. *)

Lemma value_no_step v : value v -> ~ exists v', step v v'.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** Distinct constructors give distinct terms, as with [true] and
    [false] in the chapter [Basics]. A hypothesis equating, say, [Tru]
    with an abstraction is false, and [discriminate] closes any goal
    from it. *)

Example tru_not_abs x T t : Tru <> Abs x T t.
Proof.
  intros E.
  discriminate E.
Qed.

(** Once a value is known not to step, any claim about a step from it
    follows. The tactic [exfalso] replaces the current goal by [False]:
    use it when the hypotheses contradict each other, so that the
    original goal no longer matters. We then derive the contradiction,
    here by applying [value_no_step] to [Hv]; this leaves the goal
    [exists v', step v v'], which [exists t] and [exact Hs] close. *)

Example value_step_any v t t' : value v -> step v t -> step v t'.
Proof.
  intros Hv Hs.
  exfalso.
  apply (value_no_step v Hv).
  exists t.
  exact Hs.
Qed.

(** **** Exercise: 2 stars, standard (step_deterministic)

    Prove that [step] is deterministic. Use induction on the derivation of
    [step t t1], generalising over [t2], with [inversion] on [step t t2],
    and [value_no_step] for the cases where one side is a value. The proof is given for every rule except [ST_If]; complete that case, which is like [ST_App1]. *)

Theorem step_deterministic t t1 t2 :
  step t t1 -> step t t2 -> t1 = t2.
Proof.
  intros H1.
  revert t2.
  induction H1 as
    [ x T t v Hv
    | t1 t1' t2 Hs1 IH
    | v1 t2 t2' Hv1 Hs2 IH
    | t2 t3 | t2 t3
    | t1 t1' t2 t3 Hs1 IH ]; intros u H2.
  - (* ST_AppAbs *)
    inversion H2 as [| ? ? ? Hs | ? ? t2' _ Hs | | |]; subst.
    + reflexivity.
    + inversion Hs.
    + exfalso.
      apply (value_no_step _ Hv).
      exists t2'.
      exact Hs.
  - (* ST_App1 *)
    inversion H2 as [? ? ? ? _ | ? t1'' ? Hs | ? ? t2' Hv _ | | |]; subst.
    + inversion Hs1.
    + rewrite (IH _ Hs).
      reflexivity.
    + exfalso.
      apply (value_no_step _ Hv).
      exists t1'.
      exact Hs1.
  - (* ST_App2 *)
    inversion H2 as [? ? ? ? Hv | ? t1' ? Hs | ? ? t2'' _ Hs | | |]; subst.
    + exfalso.
      apply (value_no_step _ Hv).
      exists t2'.
      exact Hs2.
    + exfalso.
      apply (value_no_step _ Hv1).
      exists t1'.
      exact Hs.
    + rewrite (IH _ Hs).
      reflexivity.
  - (* ST_IfTru *)
    inversion H2 as [| | | | | ? ? ? ? Hs]; subst.
    + reflexivity.
    + inversion Hs.
  - (* ST_IfFls *)
    inversion H2 as [| | | | | ? ? ? ? Hs]; subst.
    + reflexivity.
    + inversion Hs.
  - (* ST_If *)
    (* FILL IN HERE *)
    admit.
Admitted.
(** [] *)

(** In [step_deterministic], the line [inversion H2 as [...]; subst]
    ends with the tactic [subst]. After [inversion], the context holds
    equations such as [E : Abs x T t = t1] between a variable and a
    term; [subst] uses each of them to replace the variable by the
    term everywhere, and removes the equation. In this chapter [subst]
    is used for exactly this clean-up after [inversion]. *)

(* ################################################################# *)
(** ** The typing relation *)

(** A term with free variables can be typed only once the types of those
    variables are known. A _context_ [Γ] is a finite map from variables to
    types, and the judgement [Γ |- t : T] says that [t] has type [T] when
    its free variables have the types given by [Γ]. We write [Γ, x:T] for
    [Γ] updated to map [x] to [T], overriding any earlier type for [x].
    The rules are:

[[
        Γ(x) = T
     --------------  (t-var)
       Γ |- x : T

           Γ, x:T1 |- t : T2
     -----------------------------  (t-abs)
       Γ |- \x:T1. t : T1 -> T2

       Γ |- t1 : T1 -> T2    Γ |- t2 : T1
     -------------------------------------  (t-app)
               Γ |- t1 t2 : T2

     --------------------  (t-true)
       Γ |- true : Bool

     ---------------------  (t-false)
       Γ |- false : Bool

       Γ |- t1 : Bool    Γ |- t2 : T    Γ |- t3 : T
     -----------------------------------------------  (t-if)
            Γ |- if t1 then t2 else t3 : T
]]

    For contexts we use stdpp's finite maps [gmap string ty]. In stdpp
    notation, [∅] is the empty map, [<[x := T]> Γ] is [Γ, x:T], and
    [Γ !! x] looks up [x] and returns an [option ty], either [Some T] or
    [None]. *)

Notation context := (gmap string ty).

(** [context] is a notation, not a definition, so that plain [rewrite],
    which matches terms syntactically, sees the map type [gmap string ty]
    when it rewrites with stdpp's lookup lemmas. *)

Inductive has_type : context -> tm -> ty -> Prop :=
  | T_Var Γ x T :
      Γ !! x = Some T -> has_type Γ (Var x) T
  | T_Abs Γ x T1 T2 t :
      has_type (<[x := T1]> Γ) t T2 ->
      has_type Γ (Abs x T1 t) (Arrow T1 T2)
  | T_App Γ t1 t2 T1 T2 :
      has_type Γ t1 (Arrow T1 T2) -> has_type Γ t2 T1 ->
      has_type Γ (App t1 t2) T2
  | T_Tru Γ : has_type Γ Tru Bool
  | T_Fls Γ : has_type Γ Fls Bool
  | T_If Γ t1 t2 t3 T :
      has_type Γ t1 Bool -> has_type Γ t2 T ->
      has_type Γ t3 T -> has_type Γ (If t1 t2 t3) T.

(** A typing derivation is built by applying rules from the conclusion
    upwards, as for [clause_example] in the chapter [Induction]. The
    leaves are lookups in the context, proved with stdpp's lemmas
    [lookup_insert_eq], which states [<[x := T]> Γ !! x = Some T], and
    [lookup_insert_ne], which states that [<[x := T]> Γ !! y = Γ !! y]
    when [x <> y]. *)

Example idB_typed : has_type ∅ idB (Arrow Bool Bool).
Proof.
  apply T_Abs.
  apply T_Var.
  rewrite lookup_insert_eq.
  reflexivity.
Qed.

Example notB_typed : has_type ∅ notB (Arrow Bool Bool).
Proof.
  apply T_Abs.
  apply T_If.
  - apply T_Var.
    rewrite lookup_insert_eq.
    reflexivity.
  - apply T_Fls.
  - apply T_Tru.
Qed.

(** In [twice], the variable [f] is looked up in the context
    [<["x" := Bool]> (<["f" := Arrow Bool Bool]> ∅)]. The proof first
    skips the binding for [x]:

[[
  - apply T_Var.
    rewrite lookup_insert_ne by easy.
    rewrite lookup_insert_eq.
    reflexivity.
]]

    [lookup_insert_ne] has the side condition ["x" <> "f"], which
    [by easy] discharges. *)

(** **** Exercise: 2 stars, standard (twice_typed)

    Complete the proof that [twice] has type
    [Arrow (Arrow Bool Bool) (Arrow Bool Bool)] in the empty context. *)

Example twice_typed :
  has_type ∅ twice (Arrow (Arrow Bool Bool) (Arrow Bool Bool)).
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** Constructors are injective, as for [form] in the chapter
    [Induction]: [injection E as E1 E2] turns an equation between two
    [Arrow] types into equations between their parts. Here it feeds
    [split], which was also introduced there. *)

Example arrow_inj (T1 T2 U1 U2 : ty) :
  Arrow T1 T2 = Arrow U1 U2 -> T1 = U1 /\ T2 = U2.
Proof.
  intros E.
  injection E as E1 E2.
  split.
  - exact E1.
  - exact E2.
Qed.

(** The tactic [revert H] moves [H] from the context back into the goal;
    it is the opposite of [intros]. We use it before [induction] when the
    induction hypothesis must hold for every value of some variable [m]:
    if [m] stays in the context, the hypothesis is only about that one
    [m]. After [revert m] the goal is [forall m, ...], and [intros m]
    brings [m] back inside each case, so [IH] can be used at any number.
    Compare [arrow_neq] below, where [revert T2] plays the same role. *)

Example eqb_true_eq (n m : nat) : Nat.eqb n m = true -> n = m.
Proof.
  revert m.
  induction n as [| n IH]; intros m E.
  - destruct m.
    + reflexivity.
    + simpl in E.
      discriminate E.
  - destruct m.
    + simpl in E.
      discriminate E.
    + simpl in E.
      rewrite (IH m E).
      reflexivity.
Qed.

(** **** Exercise: 2 stars, standard (self_app_untyped)

    The self-application [\x:T. x x] has no type in the empty context,
    for any [T]. The key fact is [arrow_neq]: no type [T] equals
    [Arrow T T2]. Prove [arrow_neq] by induction on types. The example
    [self_app_untyped] that uses it is given in full, for you to read:
    [inversion] on the typing derivation reaches [T1 = Arrow T1 T2],
    which [arrow_neq] refutes. *)

Lemma arrow_neq (T T2 : ty) : T <> Arrow T T2.
Proof.
  (* FILL IN HERE *)
Admitted.

Example self_app_untyped T U : ~ has_type ∅ (Abs "x" T (App (Var "x") (Var "x"))) U.
Proof.
  intros H.
  inversion H as [| Γ x T1 T2 t Ht | | | |]; subst.
  inversion Ht as [| | Γ' t1 t2 S1 S2 H1 H2 | | |]; subst.
  inversion H1 as [Γ1 y S Hy | | | | |]; subst.
  inversion H2 as [Γ2 z S' Hz | | | | |]; subst.
  rewrite lookup_insert_eq in Hy.
  rewrite lookup_insert_eq in Hz.
  injection Hy as E1.
  injection Hz as E2.
  subst.
  exact (arrow_neq S1 T2 (eq_sym E2)).
Qed.
(** [] *)

(** **** Exercise: 2 stars, standard (type_uniqueness)

    Prove that types are unique: if [has_type Γ t T] and [has_type Γ t T'],
    then [T = T']. The cases for [T_Var], [T_Abs], [T_App], [T_Tru] and [T_Fls] are given; complete the [T_If] case. *)

Theorem type_uniqueness Γ t T T' :
  has_type Γ t T -> has_type Γ t T' -> T = T'.
Proof.
  intros H.
  revert T'.
  induction H as
    [ Γ x T Hx
    | Γ x T1 T2 t _ IH
    | Γ t1 t2 T1 T2 _ IH1 _ _
    | Γ | Γ
    | Γ t1 t2 t3 T _ _ _ IH2 _ _ ]; intros T' H'.
  - (* T_Var *)
    inversion H' as [? ? ? Hx' | | | | |]; subst.
    rewrite Hx in Hx'.
    injection Hx' as E.
    exact E.
  - (* T_Abs *)
    inversion H' as [| ? ? ? T2' ? Ht' | | | |]; subst.
    rewrite (IH _ Ht').
    reflexivity.
  - (* T_App *)
    inversion H' as [| | ? ? ? T1' ? Ht1' _ | | |]; subst.
    injection (IH1 _ Ht1') as E1 E2.
    exact E2.
  - (* T_Tru *)
    inversion H'.
    reflexivity.
  - (* T_Fls *)
    inversion H'.
    reflexivity.
  - (* T_If *)
    (* FILL IN HERE *)
    admit.
Admitted.
(** [] *)

(** **** Exercise: 2 stars, standard (arrow_arrow_bool)

    Give a term of type [Arrow (Arrow Bool Bool) Bool], and prove that
    your term has that type in the empty context. *)

Definition applyTru : tm.
Admitted.

Example applyTru_typed : has_type ∅ applyTru (Arrow (Arrow Bool Bool) Bool).
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** **** Exercise: 2 stars, standard (typed_closed)

    Prove that if [has_type ∅ t T] then [t] is closed, that is,
    [free_in x t = false] for every [x]. The induction needs a general
    context, so it goes through a lemma [typed_not_free]: a variable that
    the context does not mention is not free in a typed term. That lemma
    is given, with its proof left out; prove only [typed_closed] from
    it. *)

Lemma typed_not_free Γ t T x :
  has_type Γ t T -> Γ !! x = None -> free_in x t = false.
Proof.
Admitted.

Theorem typed_closed t T :
  has_type ∅ t T -> forall x, free_in x t = false.
Proof.
  (* FILL IN HERE *)
Admitted.
(** [] *)

(** **** Exercise: 2 stars, standard (compose)

    The composition [compose] takes closed functions [f] and [g] of type
    [Arrow Bool Bool]. Two claims hold: [App (App compose f) g] has type
    [Arrow Bool Bool], and, when [f], [g] and [b] are values,
    [App (App (App compose f) g) b] reduces to [App f (App g b)]. The
    definition [compose] and the second claim, [compose_reduces], are
    given. Prove the first claim, [compose_typed]; it is built like
    [twice_typed]. *)

Definition compose : tm :=
  Abs "f" (Arrow Bool Bool)
    (Abs "g" (Arrow Bool Bool)
       (Abs "x" Bool (App (Var "f") (App (Var "g") (Var "x"))))).

Lemma compose_typed f g :
  has_type ∅ f (Arrow Bool Bool) -> has_type ∅ g (Arrow Bool Bool) ->
  has_type ∅ (App (App compose f) g) (Arrow Bool Bool).
Proof.
  (* FILL IN HERE *)
Admitted.

Lemma compose_reduces f g b :
  has_type ∅ f (Arrow Bool Bool) -> has_type ∅ g (Arrow Bool Bool) ->
  value f -> value g -> value b ->
  multistep (App (App (App compose f) g) b) (App f (App g b)).
Proof.
  intros Hf Hg Vf Vg Vb.
  assert (Cf := typed_closed _ _ Hf).
  assert (Cg := typed_closed _ _ Hg).
  (* Substitute f for "f" in the body of compose. *)
  eapply rtc_l.
  { apply ST_App1. apply ST_App1. apply ST_AppAbs. exact Vf. }
  (* Substitute g for "g". *)
  eapply rtc_l.
  { apply ST_App1. apply ST_AppAbs. exact Vg. }
  (* Substitute b for "x". *)
  eapply rtc_l.
  { apply ST_AppAbs. exact Vb. }
  (* Compute the substitutions; f and g are closed, so they do not change. *)
  cbn.
  repeat case_bool_decide; try easy.
  rewrite (subst_not_free "g" g f (Cf "g")).
  rewrite (subst_not_free "x" b f (Cf "x")).
  cbn.
  repeat case_bool_decide; try easy.
  rewrite (subst_not_free "x" b g (Cg "x")).
  apply rtc_refl.
Qed.
(** [] *)

(** A reference card for the tactics used in this chapter. Those from
    earlier chapters are [reflexivity], [simpl], [intros], [rewrite],
    [destruct], [exact], [discriminate], [induction], [injection],
    [apply], [assert], [exists], [inversion] and [revert].
    - [destruct e eqn:Hb]: split on [e] and record the outcome as a
      hypothesis [Hb] ([subst_self]).
    - [eapply L]: like [apply], but may leave a variable open, to be
      filled in by a later step ([rtc_l] in [multistep_notB]).
    - [apply L with (x := e)]: [apply] with a named argument given
      explicitly ([T_App] with [T1 := Bool]).
    - [exfalso]: change the goal to [False], to use a contradiction
      such as [value_no_step].
    - [subst]: replace each variable by the term it equals, using the
      equations in the context.
    - [tac by tac']: run [tac] and discharge its side goal with [tac']
      ([rewrite lookup_insert_ne by easy]).
    - [easy]: close simple goals (by [reflexivity], [assumption],
      [discriminate] and similar).

    The stdpp tactic [case_bool_decide] splits on a [bool_decide]
    test and records the proposition in the context. *)

(** The next chapter, [safety.v], proves that well-typed terms do not
    get stuck: progress and preservation. *)

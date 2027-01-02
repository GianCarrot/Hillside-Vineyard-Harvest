(define (domain hillside_vineyard_harvest_p4_ros)
  (:requirements :strips :typing :durative-actions)
  (:types
    location              ;; Nodes in the vineyard map
    vineyard-row          ;; Rows of vines to be harvested
    crate                 ;; Containers used to collect and transport grapes
    variety               ;; Grape varieties (e.g., nebbiolo, barbera)
    tank                  ;; Fermentation tanks where grapes are unloaded
    picker                ;; Workers who harvest grapes
    hauler                ;; Vehicles that transport crates of grapes           
    trailer               ;; Trailers towed by haulers that carry crates of grapes  
    num                   ;; Numeric type for trailer load counts
  )

  (:predicates
    ;; Positional predicates
    (picker-at ?p - picker ?l - location)
    (hauler-at ?h - hauler ?l - location)
    (tank-at ?t - tank ?l - location)
    (crate-at ?c - crate ?l - location)
    (vineyard-row-at ?v - vineyard-row ?l - location)

    ;; Static topology predicates
    (flat-track-connected ?l1 - location ?l2 - location)
    (steep-track-connected ?l1 - location ?l2 - location)
    (is-wash-station ?l - location)

    ;; Vineyard-row state predicates
    (vineyard-row-harvested ?v - vineyard-row)
    (vineyard-row-unharvested ?v - vineyard-row)
    (vineyard-row-variety ?v - vineyard-row ?var - variety)

    ;; Crate state predicates
    (crate-contains-variety ?c - crate ?var - variety)
    (is-crate-empty ?c - crate)
    (is-crate-clean ?c - crate)
    (is-crate-dirty ?c - crate)

    ;; Tank state predicates
    (tank-contains-variety ?t - tank ?var - variety)

    ;; Hauler & Trailer predicates
    (is-tracked ?h - hauler)
    (hauler-tows ?h - hauler ?tr - trailer)
    (crate-on-trailer ?c - crate ?tr - trailer)
    (trailer-load ?tr - trailer ?n - num)
    (trailer-capacity ?tr - trailer ?max - num)
    (trailer-not-full ?tr - trailer ?n - num)
    (next ?n1 - num ?n2 - num)

    ;; Resource availability predicates
    (picker-free ?p - picker)
    (hauler-free ?h - hauler)
  )

  ;; Picker actions
  (:durative-action move-picker-flat
    :parameters (?p - picker ?from - location ?to - location)
    :duration (= ?duration 10)
    :condition (and
      (at start (picker-free ?p))
      (at start (picker-at ?p ?from))
      (over all (flat-track-connected ?from ?to))
    )
    :effect (and
      (at start (not (picker-free ?p)))
      (at start (not (picker-at ?p ?from)))
      (at end (picker-at ?p ?to))
      (at end (picker-free ?p))
    )
  )

  (:durative-action move-picker-steep
    :parameters (?p - picker ?from - location ?to - location)
    :duration (= ?duration 20)
    :condition (and
      (at start (picker-free ?p))
      (at start (picker-at ?p ?from))
      (over all (steep-track-connected ?from ?to))
    )
    :effect (and
      (at start (not (picker-free ?p)))
      (at start (not (picker-at ?p ?from)))
      (at end (picker-at ?p ?to))
      (at end (picker-free ?p))
    )
  )

  ;; Design choice: picker harvests directly into a crate resting on a hauler's trailer
  (:durative-action harvest-vineyard-row-on-trailer
    :parameters (?p - picker ?h - hauler ?tr - trailer ?v - vineyard-row ?l - location ?var - variety ?c - crate)
    :duration (= ?duration 15)
    :condition (and
      (at start (picker-free ?p))
      (at start (hauler-free ?h))
      (over all (picker-at ?p ?l))
      (over all (hauler-at ?h ?l))
      (over all (hauler-tows ?h ?tr))
      (over all (crate-on-trailer ?c ?tr))
      (over all (vineyard-row-at ?v ?l))
      (over all (vineyard-row-variety ?v ?var))
      (at start (vineyard-row-unharvested ?v))
      (at start (is-crate-empty ?c))
      (over all (is-crate-clean ?c))
    )
    :effect (and
      (at start (not (picker-free ?p)))
      (at start (not (hauler-free ?h)))
      (at start (not (vineyard-row-unharvested ?v)))
      (at end (vineyard-row-harvested ?v))
      (at end (crate-contains-variety ?c ?var))
      (at end (not (is-crate-empty ?c)))
      (at end (picker-free ?p))
      (at end (hauler-free ?h))
    )
  )

  ;; Hauler actions (trailer moves automatically with its towing hauler)
  (:durative-action move-hauler-flat
    :parameters (?h - hauler ?from - location ?to - location)
    :duration (= ?duration 10)
    :condition (and
      (at start (hauler-free ?h))
      (at start (hauler-at ?h ?from))
      (over all (flat-track-connected ?from ?to))
    )
    :effect (and
      (at start (not (hauler-free ?h)))
      (at start (not (hauler-at ?h ?from)))
      (at end (hauler-at ?h ?to))
      (at end (hauler-free ?h))
    )
  )

  (:durative-action move-hauler-steep
    :parameters (?h - hauler ?from - location ?to - location)
    :duration (= ?duration 20)
    :condition (and
      (at start (hauler-free ?h))
      (at start (hauler-at ?h ?from))
      (over all (is-tracked ?h))
      (over all (steep-track-connected ?from ?to))
    )
    :effect (and
      (at start (not (hauler-free ?h)))
      (at start (not (hauler-at ?h ?from)))
      (at end (hauler-at ?h ?to))
      (at end (hauler-free ?h))
    )
  )

  (:durative-action load-crate-onto-trailer
    :parameters (?h - hauler ?tr - trailer ?c - crate ?l - location ?n - num ?n1 - num)
    :duration (= ?duration 5)
    :condition (and
      (at start (hauler-free ?h))
      (over all (hauler-at ?h ?l))
      (over all (hauler-tows ?h ?tr))
      (at start (crate-at ?c ?l))
      (at start (trailer-load ?tr ?n))
      (over all (next ?n ?n1))
      (over all (trailer-not-full ?tr ?n))
    )
    :effect (and
      (at start (not (hauler-free ?h)))
      (at start (not (crate-at ?c ?l)))
      (at start (not (trailer-load ?tr ?n)))
      (at end (crate-on-trailer ?c ?tr))
      (at end (trailer-load ?tr ?n1))
      (at end (hauler-free ?h))
    )
  )

  (:durative-action unload-crate-from-trailer
    :parameters (?h - hauler ?tr - trailer ?c - crate ?l - location ?n - num ?n1 - num)
    :duration (= ?duration 5)
    :condition (and
      (at start (hauler-free ?h))
      (over all (hauler-at ?h ?l))
      (over all (hauler-tows ?h ?tr))
      (at start (crate-on-trailer ?c ?tr))
      (at start (trailer-load ?tr ?n1))
      (over all (next ?n ?n1))
    )
    :effect (and
      (at start (not (hauler-free ?h)))
      (at start (not (crate-on-trailer ?c ?tr)))
      (at start (not (trailer-load ?tr ?n1)))
      (at end (crate-at ?c ?l))
      (at end (trailer-load ?tr ?n))
      (at end (hauler-free ?h))
    )
  )

  (:durative-action wash-crate
    :parameters (?h - hauler ?tr - trailer ?c - crate ?l - location)
    :duration (= ?duration 8)
    :condition (and
      (at start (hauler-free ?h))
      (over all (hauler-at ?h ?l))
      (over all (hauler-tows ?h ?tr))
      (over all (crate-on-trailer ?c ?tr))
      (over all (is-wash-station ?l))
      (over all (is-crate-empty ?c))
      (at start (is-crate-dirty ?c))
    )
    :effect (and
      (at start (not (hauler-free ?h)))
      (at end (is-crate-clean ?c))
      (at end (not (is-crate-dirty ?c)))
      (at end (hauler-free ?h))
    )
  )

  ;; Design choice: crate is poured into a tank directly from the trailer
  (:durative-action unload-crate-into-tank
    :parameters (?h - hauler ?tr - trailer ?c - crate ?t - tank ?l - location ?var - variety)
    :duration (= ?duration 6)
    :condition (and
      (at start (hauler-free ?h))
      (over all (hauler-at ?h ?l))
      (over all (hauler-tows ?h ?tr))
      (over all (crate-on-trailer ?c ?tr))
      (over all (tank-at ?t ?l))
      (at start (crate-contains-variety ?c ?var))
    )
    :effect (and
      (at start (not (hauler-free ?h)))
      (at start (not (crate-contains-variety ?c ?var)))
      (at end (tank-contains-variety ?t ?var))
      (at end (is-crate-empty ?c))
      (at end (not (is-crate-clean ?c)))
      (at end (is-crate-dirty ?c))
      (at end (hauler-free ?h))
    )
  )
)